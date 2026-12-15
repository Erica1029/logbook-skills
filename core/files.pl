# Local routing and byte-preserving intake. All paths are relative to the project.
use strict;
use warnings;
use utf8;
use File::Basename qw(basename);
use File::Temp qw(tempfile);
our ($book,$isd,$day,$time,%courses);

sub destination {
    my ($topic,$kind)=@_;
    if ($isd) {
        return unless exists $courses{$topic};
        my ($dir,$extra)=@{$courses{$topic}};
        my %map=(syllabus=>'01_syllabus',lecture=>'02_lectures',reading=>'03_readings',
                 note=>'04_notes',assignment=>'05_assignments',group=>'06_group_project',special=>$extra);
        return unless exists $map{$kind};
        return ($dir.'/',$map{$kind});
    }
    validate_topic($topic);
    my %map=(source=>'01_SOURCES',note=>'02_NOTES',work=>'03_WORK',output=>'04_OUTPUTS');
    return unless exists $map{$kind};
    return ('',$map{$kind});
}

sub new_task {
    my ($topic,$folder,$id)=@_;
    task_id($id);
    my $dir="$folder/$id";
    my $p="$dir/README.md";
    if (-e safe_path($dir)) {
        fail('existing task has no readable README; inspect manually') unless -f safe_path($p);
        content($p);
        print "EXISTING $p\n";
        return;
    }
    my $why='核实目标、约束和当前版本。';
    if ($isd) {
        my (undef,undef,undef,$heading,$focus)=split /\t/,(grep {/^\Q$topic\E\t/} split /\n/,content("$book/courses.tsv"))[0];
        $why=$focus;
    }
    my $body="# $topic · $id\n\n$why\n\n## 当前工作\n\n尚待核对目标、所依据的原件和下一步。\n\n".
        "## 版本与证据\n\n保留相对路径与核查范围。涉及设计稿记录已核对的节点、版本和日期，不能确认的部分留空。\n\n".
        "## 决定与反馈\n\n只记确认过的结论，提案和反馈另标来源。文件导出、团队同意和实际提交分别核实。\n";
    folder($dir);
    atomic($p,undef,$body);
    print "CREATED $p\n";
}

sub known_copy {
    my ($index,$base,$sha,$topic)=@_;
    my $bad=0;
    for my $line (split /\n/,$index) {
        next unless $line =~ /\b\Q$sha\E\b/i;
        my ($r)=$line =~ /\]\(([-a-zA-Z0-9_.%~\/]+)\)/;
        if (!defined($r)) { $bad=1; next }
        $r =~ s/%([0-9A-Fa-f]{2})/chr(hex($1))/ge;
        $r=chars($r);
        my ($dir)=split '/',$r;
        my $allowed=$isd ? qr/\A(?:01_syllabus|02_lectures|03_readings|04_notes|05_assignments|06_group_project|\Q$courses{$topic}[1]\E)\z/
                         : qr/\A(?:01_SOURCES|02_NOTES|03_WORK|04_OUTPUTS)\z/;
        fail('indexed path is outside the subject') unless $dir =~ $allowed;
        my $full=$base.$r;
        if (-f safe_path($full) && digest($full) eq $sha) {return $r}
        $bad=1;
    }
    fail('index points to an unavailable or modified source; inspect before reusing') if $bad;
    return undef;
}
sub copy_once {
    my ($source,$dir,$orig,$sha)=@_;
    my ($stem,$ext)=$orig =~ /^(.+)(\.[a-zA-Z0-9]+)$/;
    fail('bad file name') unless defined $ext;
    my $p="$dir/$orig";
    if (-e safe_path($p)) {
        return ($p,'REUSED') if digest($p) eq $sha;
        $p="$dir/$stem--".substr($sha,0,12).$ext;
        if (-e safe_path($p)) {
            fail('version conflict') unless digest($p) eq $sha;
            return ($p,'REUSED');
        }
    }
    my $h=reader($source);
    my ($out,$tmp)=tempfile('.intake-XXXXXXXX',DIR=>safe_path($dir),UNLINK=>1);
    binmode $out;
    while (1) {
        my $n=read($h,my $buffer,65536);
        fail('source read error') unless defined $n;
        last unless $n;
        print {$out} $buffer or fail('source copy error');
    }
    close $out or fail('close copy error');
    open(my $readback,'<:raw',$tmp) or fail('copy cannot be read');
    fail('source changed while copying') unless Digest::SHA->new(256)->addfile($readback)->hexdigest eq $sha;
    link($tmp,safe_path($p)) or fail('destination occupied');
    unlink($tmp) or fail('temporary cleanup');
    fail('stored copy mismatch') unless digest($p) eq $sha;
    return ($p,'COPIED');
}
sub file_action {
    my ($op,$topic,$kind,@args)=@_;
    fail('expected TOPIC and KIND') unless defined $kind;
    my ($base,$to)=destination($topic,$kind);
    if (!defined($to)) {
        fail('unconfirmed topic or category; keep in inbox') unless $op eq 'route';
        print "REVIEW 00_INBOX/ · 归属待核，未改文件\n"; return;
    }
    my $root=$base.$to;
    fail('missing project folder') unless -d safe_path($root);
    my $allows_task= $kind =~ /^(work|assignment|group|special)$/;
    if ($op eq 'task') {
        fail('create one work, group, assignment or special task') unless $allows_task && @args==1;
        lock_book(); return new_task($topic,$root,@args);
    }
    if ($op eq 'intake') {
        fail('requires specific file approval') unless @args && pop(@args) eq '--approved';
    }
    my $source=shift @args;
    my $task='';
    my $week='—';
    if (@args>=2 && $args[0] eq '--task' && $allows_task) {
        shift @args; $task=task_id(shift @args);
        $to.="/$task";
        fail('create the task first') unless -f safe_path($base.$to.'/README.md');
    }
    if (@args>=2 && $args[0] eq '--week' && $isd && $op eq 'intake') {
        shift @args; $week=shift @args;
        fail('invalid week') unless $week =~ /^W(?:0[1-9]|[1-4][0-9]|5[0-3])$/;
    }
    fail('unexpected arguments') if @args;
    if (!defined $source) {
        fail('no inbox file') if $op eq 'intake';
        print "ROUTE $base$to/\n"; return;
    }
    my $inbox= $source =~ m{^00_INBOX/};
    fail('wrong course or scope') unless $inbox || ($op eq 'route' && ($isd ? $source =~ m{^\Q$base\E} :
        $source =~ m{^(?:01_SOURCES|02_NOTES|03_WORK|04_OUTPUTS)/}));
    my $index=$base.'SOURCE_INDEX.md';
    if ($op eq 'route') {
        my $sha=digest($source);
        my $s=content($index);
        print "SHA256 $sha ",($s =~ /\b\Q$sha\E\b/i ? 'INDEX_MATCH' : 'NOT_INDEXED'),"\nROUTE $base$to/\n";
        return;
    }
    my $orig=basename($source);
    my $file=safe_path($source);
    fail('unsupported or sensitive file') unless -f $file && (stat $file)[3]==1 && !-x $file && -s $file &&
        length(bytes($orig))<=220 && !sensitive($source) &&
        $orig =~ /\A[\p{L}\p{M}\p{N} _.,()+&'-]+\.(?:pdf|txt|md|csv|tsv|json|pptx|xlsx|docx|png|jpe?g|webp|heic|mov|mp4|key|fig)\z/i;
    my ($channel,$scope)=split /\t/,input(undef),2;
    text_line($channel,80); text_line($scope,140);
    lock_book();
    my $old=content($index);
    fail('index must end in a newline') unless $old =~ /\n\z/;
    my $sha=digest($source);
    my $id=hash(join "\t",$topic,$kind,$task,$week,NFC($orig),$sha,NFC($channel),NFC($scope));
    my $rel=known_copy($old,$base,$sha,$topic);
    my $mode='REUSED';
    if ($rel && index($old,"<!-- intake $id -->")>=0) {
        print "UNCHANGED $base$rel\nSHA256 $sha\n"; return;
    }
    fail('index receipt missing its hash') if index($old,"<!-- intake $id -->")>=0;
    if (!defined $rel) {
        my $dest;
        ($dest,$mode)=copy_once($source,$base.$to,$orig,$sha);
        $rel=substr($dest,length($base));
    }
    fail('source changed before indexing') unless digest($source) eq $sha;
    my $tag=join ' · ',grep {length} ($topic,$kind,$task);
    my $link='['.escape_md($orig).']('.url($rel).')';
    my $line='| '.$link.' | '.escape_md($channel)." | $week | $day | ".escape_md($scope)." · $tag · SHA-256 $sha <!-- intake $id --> |\n";
    fail('source index is full') if length(bytes($old.$line))>4_000_000;
    atomic($index,$old,$old.$line);
    print "$mode $base$rel\nINDEXED $index\nSHA256 $sha\n";
}
1;
