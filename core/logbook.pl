#!/usr/bin/perl
# Logbook 2.0 · project-local, UTF-8, Perl core only. No shell commands or network.
use strict;
use warnings;
use utf8;
use Cwd qw(getcwd);
use File::Basename qw(basename);
use File::Temp qw(tempfile);
use Fcntl qw(:DEFAULT :flock);
use Digest::SHA qw(sha256_hex);
use Encode qw(encode decode FB_CROAK);
use Unicode::Normalize qw(NFC NFKC);
use POSIX qw(strftime tzset);
use Time::Piece ();
use Time::HiRes ();
use FindBin qw($RealBin);

umask 0077;
binmode STDOUT, ':encoding(UTF-8)';
binmode STDERR, ':encoding(UTF-8)';
sub fail { die "ERROR $_[0]\n" }
sub bytes { encode('UTF-8', $_[0]) }
sub chars { my $s=shift; return decode('UTF-8',$s,FB_CROAK) }
sub hash { sha256_hex(bytes($_[0])) }
sub check_id { fail('invalid ID') unless defined $_[0] && $_[0] =~ /\A[a-f0-9]{24}\z/ }
sub text_line {
    my ($s,$len)=@_;
    fail('check one-line length or privacy') unless defined($s) && $s =~ /\S/ && length($s) <= $len && !sensitive($s);
    return $s;
}
sub sensitive {
    my $s=NFKC($_[0]);
    return $s =~ m{(?:[a-z]+://|www\.|/users/|/home/|[a-z]:\\|[\w.+-]+\@[\w.-]+\.\w+|(?<![a-z0-9])(?:password|token|cookie|api[_ -]?key|bearer|secret|private[_ -]?key)(?![a-z0-9])|sk-[\w-]{10,}|gh[pousr]_[\w-]+|github_pat_|密码|凭据|验证码|身份证|私聊|访谈原文|客户姓名|学生证号|学号|密钥|(?<!\d)\d{8,}(?!\d)|[\p{C}<>]|\]\()}i;
}
sub input {
    my ($len)=@_;
    my $buf='';
    while (length($buf) < 4097) {
        my $n=read(STDIN,my $block,4097-length($buf));
        fail('stdin read') unless defined $n;
        last unless $n;
        $buf.=$block;
    }
    fail('invalid input') if !length($buf) || length($buf)>4096;
    my $v=chars($buf);
    $v =~ s/\r?\n\z//;
    return defined($len) ? text_line($v,$len) : $v;
}
sub escape_md {
    my $s=shift;
    $s =~ s/([\\\[\]*_#|~\x60])/\\$1/g;
    return $s;
}
sub url {
    my $u=bytes(shift);
    $u =~ s{([^A-Za-z0-9_.~/-])}{sprintf('%%%02X',ord($1))}ge;
    return $u;
}
sub safe_path {
    my $p=shift;
    fail('unsafe path') if !defined($p) || length($p)>600 || $p =~ m{[\p{C}\\]|^/|//|/$} || $p eq '';
    my $q='';
    for my $part (split '/', $p) {
        fail('hidden or relative segment') if $part eq '' || $part =~ /^\./;
        $q.=($q ? '/' : '').$part;
        fail('symlink rejected') if -l bytes($q);
    }
    return bytes($p);
}
sub folder {
    my $p=shift;
    my $q='';
    for (split '/',$p) {
        $q.=($q?'/':'').$_;
        my $b=safe_path($q);
        next if -d $b;
        mkdir($b,0700) or fail('cannot create directory');
    }
}
sub reader {
    my $f=safe_path(shift);
    fail('missing regular file') unless -f $f;
    sysopen(my $h,$f,O_RDONLY | O_NOFOLLOW) or fail('cannot read file');
    fail('refuse linked or special file') unless -f $h && (stat $h)[3]==1;
    binmode $h;
    return $h;
}
sub content {
    my $h=reader(shift);
    fail('oversized note') if -s $h > 4_000_000;
    local $/;
    return chars(scalar(<$h>) // '');
}
sub digest { my $h=reader(shift); return Digest::SHA->new(256)->addfile($h)->hexdigest }
sub same {
    my ($p,$old)=@_;
    return -e safe_path($p) ? defined($old) && content($p) eq $old : !defined($old);
}
sub atomic {
    my ($p,$old,$after)=@_;
    my $target=safe_path($p);
    my ($dir)=$p =~ m{\A(.+)/[^/]+\z};
    fail('edit conflict') unless same($p,$old);
    return 'UNCHANGED' if defined($old) && $after eq $old;
    my $data=bytes($after);
    fail('size limit') if length($data)>4_000_000;
    my ($h,$name)=tempfile('.logbook-XXXXXXXX', DIR=>defined $dir ? safe_path($dir) : '.', UNLINK=>1);
    binmode $h;
    print {$h} $data or fail('write failed');
    close $h or fail('close failed');
    fail('concurrent edit') unless same($p,$old);
    if (defined $old) { rename($name,$target) or fail('atomic replacement failed') }
    else { link($name,$target) or fail('create failed') }
    # Remove only our private temporary link before the hard-link check on readback.
    unlink($name) or fail('temporary cleanup') if !defined($old);
    fail('readback failed') unless content($p) eq $after;
    return 'SAVED';
}
sub managed_body {
    my $s=shift;
    my ($sha,$body)= $s =~ /\A<!-- logbook-view-v2 ([a-f0-9]{64}) -->\n(.*)\z/s;
    fail('edited view preserved; inspect it before rebuilding') unless $sha && hash($body) eq $sha;
    return $body;
}
sub view {
    my ($file,$body)=@_;
    my $old = -e safe_path($file) ? content($file) : undef;
    managed_body($old) if defined $old;
    return atomic($file,$old,'<!-- logbook-view-v2 '.hash($body)." -->\n".$body);
}

our ($book,$isd,$day,$time,$lock,%courses);
sub stop_if_paused {
    if (-e safe_path("$book/MODE") && content("$book/MODE") ne "ACTIVE\n") {
        print "PAUSED\n"; exit 0;
    }
}
sub lock_book {
    my ($purpose)=@_;
    return if defined $lock;
    my $p=safe_path("$book/write.lock");
    fail('invalid lock') if -e $p && (!-f $p || (stat $p)[3]!=1);
    sysopen($lock,$p,O_RDWR|O_CREAT|O_NOFOLLOW,0600) or fail('lock open');
    local $SIG{ALRM}=sub {fail('busy; reuse the same turn key later')};
    alarm 10;
    flock($lock,LOCK_EX) or fail('lock failed');
    alarm 0;
    # A pause may have completed while this writer waited for input or the lock.
    stop_if_paused() unless defined($purpose) && $purpose eq 'mode';
}
sub date_ok {
    my $d=shift;
    fail('invalid date') unless defined($d) && $d =~ /\A20\d\d-\d\d-\d\d\z/;
    my $v=eval {Time::Piece->strptime($d,'%Y-%m-%d')->strftime('%Y-%m-%d')};
    fail('invalid date') unless $v && $v eq $d;
    return $d;
}
sub validate_topic {
    my $t=shift;
    fail('invalid topic') unless defined($t) && $t =~ /\A[A-Z][A-Z0-9_-]{0,31}\z/ && !sensitive($t);
    fail('unselected topic') if $isd && !$courses{$t} && $t !~ /\A(?:HQ|PROJECT|GENERAL|SETUP)\z/;
    return $t;
}
sub task_id {
    my $id=shift;
    fail('invalid task key') unless defined($id) && $id =~ /\A[A-Za-z][A-Za-z0-9_-]{0,31}\z/ && !sensitive($id);
    return $id;
}
sub days {
    opendir(my $d,safe_path($book)) or fail('missing logbook');
    my @dates=sort map {substr($_,0,10)} grep {/\A20\d\d-\d\d-\d\d\.md\z/} readdir($d);
    closedir($d);
    return @dates;
}
sub header {
    return ($isd ? "<!-- isd-day-v1 -->\n# $_[0] · 学期日志\n" : "<!-- logbook-day-v2 -->\n# $_[0] · Logbook\n");
}
sub entries {
    my ($d,$source)=@_;
    date_ok($d);
    my $raw=defined($source) ? $source : content("$book/$d.md");
    my $head=header($d);
    fail("unmanaged date file $d") unless index($raw,$head)==0 && $raw =~ /\n\z/;
    my ($t,@items,%headings,%seen);
    for my $line (split /\n/,substr($raw,length($head))) {
        next if $line eq '';
        if ($line =~ /^## ([A-Z0-9_-]+)$/) {
            $t=validate_topic($1);
            fail("duplicate topic $d") if $headings{$t}++;
            next;
        }
        my ($when,$back,$kind,$body,$id)=$line =~ /^- ((?:[01]\d|2[0-3]):[0-5]\d) · (补录 · )?(问答|讨论|决定|交付|核查|更正|下一步|待核|反馈|偏好) · (.+?) <!-- ([a-f0-9]{24}) -->$/;
        fail("invalid date entry $d") unless $t && $id && !$seen{$id}++;
        my ($task)=$body =~ s/^\x60([A-Za-z][A-Za-z0-9_-]{0,31})\x60 · // ? $1 : '';
        my $ref='';
        if ($body =~ s{ · \[依据\]\(([\w./%~-]+)\)$}{}) {
            my $u=$1;
            my $prefix=$isd ? '../../' : '../';
            fail("bad reference $d") unless index($u,$prefix)==0;
            $u=substr($u,length $prefix);
            $u =~ s/%([0-9a-fA-F]{2})/chr(hex($1))/ge;
            $ref=chars($u);
            check_ref($t,$ref,0);
        }
        fail("unsafe entry $d") if sensitive($body);
        push @items,{date=>$d,time=>$when,topic=>$t,kind=>$kind,task=>$task,body=>$body,ref=>$ref,id=>$id,line=>$line};
    }
    return @items;
}
sub check_ref {
    my ($t,$ref,$exists)=@_;
    fail('use a non-sensitive local handoff Markdown file') if sensitive($ref) || $ref !~ /\.md\z/i || $ref =~ m{(?:^|/)(?:00_INBOX|99_archive|LOGBOOK|TOOLS|raw|private|sources|01_SOURCES)(?:/|$)}i;
    my $path=safe_path($ref);
    fail('missing reference') if $exists && (!-f $path || (stat $path)[3]!=1);
    fail('wrong course reference') if $courses{$t} && index($ref,$courses{$t}[0].'/')!=0;
}
sub ordered {
    my @rows=@_;
    return sort { $a->{date} cmp $b->{date} || $a->{time} cmp $b->{time} } @rows;
}
sub recent {
    my ($t,$task)=@_;
    validate_topic($t);
    task_id($task) if defined $task;
    my $n=0;
    for my $d (reverse days()) {
        my @r=entries($d);
        for (reverse ordered(@r)) {
            next if $_->{topic} ne $t || (defined $task && $task ne $_->{task});
            my $l=$_->{line}; $l =~ s/ <!-- [a-f0-9]+ -->$//;
            print "$d $t $l\n";
            return if ++$n==5;
        }
    }
    print "NO_ENTRIES\n" unless $n;
}
sub search {
    my ($topic,@args)=@_;
    fail('one topic required') unless defined $topic;
    validate_topic($topic);
    my $task;
    if (@args>=2 && $args[0] eq '--task') {shift @args; $task=task_id(shift @args)}
    my ($start,$end)=('2000-01-01',$day);
    if (@args==2) {($start,$end)=map {date_ok($_)} splice(@args,0,2)}
    fail('search TOPIC [--task ID] [START END]') if @args || $start gt $end || $end gt $day;
    my $term=lc NFC(input(60));
    my $count=0;
    for my $d (reverse days()) {
        next if $d lt $start || $d gt $end;
        for my $e (reverse ordered(entries($d))) {
            next if $e->{topic} ne $topic || (defined $task && $e->{task} ne $task);
            my $body=$e->{body};
            $body =~ s/\\([\\\[\]*_#|~\x60])/$1/g;
            next if index(lc(NFC($body)),$term)<0;
            print "$d $e->{time} $topic $e->{kind} $body";
            print " · $e->{ref}" if $e->{ref};
            print "\n"; return if ++$count>=10;
        }
    }
    print "NO_MATCH\n" unless $count;
}

# The small derivative stores only dates, local file stamps and opaque turn hashes.
# Rebuild a row after a crash or v1 import without resending old notes to the assistant.
sub file_stamp {
    my $p=shift;
    my @s=Time::HiRes::stat(safe_path($p));
    fail('not a log file') unless @s && -f safe_path($p) && $s[3]==1;
    return substr(hash(join '/',@s[0,1,7,9,10]),0,20);
}
sub turn_table {
    my ($newkey,$d,$today)=@_;
    my $file="$book/turns.tsv";
    my $raw=-e safe_path($file) ? managed_body(content($file)) : '';
    my (%index,%table);
    for my $line (split /\n/,$raw) {
        my ($dt,$mark,@ids)=split /\t/,$line;
        fail('bad turn index') unless defined($mark) && $mark =~ /^[a-f0-9]{20}$/;
        $index{$dt}=[$mark,@ids];
    }
    my @known;
    for my $date (days()) {
        my $mark=file_stamp("$book/$date.md");
        my $row=$index{$date};
        if (!$row || $row->[0] ne $mark) {
            my @entries=$date eq $d ? @$today : entries($date);
            $row=[$mark,map {$_->{id}} @entries];
        }
        $table{$date}=$row;
        if (grep {$_ eq $newkey} @$row) {
            my @entries=$date eq $d ? @$today : entries($date);
            push @known,grep {$_->{id} eq $newkey} @entries;
        }
    }
    fail('multiple existing turn keys') if @known>1;
    return (\%table,@known);
}
sub cache_turns {
    my ($table,$d,$parsed)=@_;
    $table->{$d}=[file_stamp("$book/$d.md"),map {$_->{id}} @$parsed];
    my $text=join '',map {join("\t",$_,@{$table->{$_}})."\n"} sort keys %$table;
    view("$book/turns.tsv",$text);
}

sub note {
    my ($d,$when,$back,$topic,$kind,$key,@args)=@_;
    validate_topic($topic);
    my %english=(question=>'问答',discussion=>'讨论',decision=>'决定',delivery=>'交付',check=>'核查',correction=>'更正',next=>'下一步',open=>'待核',feedback=>'反馈',preference=>'偏好');
    $kind=$english{$kind} // $kind if defined $kind;
    fail('bad note kind or turn key') unless defined($key) && $kind =~ /\A(?:问答|讨论|决定|交付|核查|更正|下一步|待核|反馈|偏好)\z/ && $key =~ /\A[a-zA-Z0-9_-]{6,100}\z/;
    my $task='';
    if (@args>=2 && $args[-2] eq '--task') { $task=task_id(pop @args); pop @args }
    fail('arguments') if @args>1;
    my $ref=shift @args;
    fail('preference candidates cannot include a task or path') if $kind eq '偏好' && ($ref || $task);
    check_ref($topic,$ref,1) if defined $ref;
    my $link=defined($ref) ? ' · [依据]('.($isd?'../../':'../').url($ref).')' : '';
    my $msg=input(210);
    my $id=substr(hash($key),0,24);
    my $entry=($back ? '补录 · ' : '')."$kind · ".($task ? "\x60$task\x60 · " : '').escape_md($msg).$link." <!-- $id -->";
    lock_book();
    my $file="$book/$d.md";
    my $old= -e safe_path($file) ? content($file) : undef;
    my $text=$old // header($d);
    my @items=entries($d,$text);
    my ($table,@check)=turn_table($id,$d,\@items);
    for my $e (@check) {
        next unless $e->{id} eq $id;
        fail('turn key conflict, original preserved') unless $e->{topic} eq $topic && $e->{line} =~ /^\- \d\d:\d\d · \Q$entry\E$/ && (!$back || ($d eq $e->{date} && $when eq $e->{time}));
        print "UNCHANGED $book/$e->{date}.md $topic $msg [$id]\n";
        return;
    }
    my $line="- $when · $entry\n";
    if ($text =~ /^## \Q$topic\E$/m) { $text =~ s/(^## \Q$topic\E\n.*?)(?=\n## |\z)/$1$line/ms }
    else { $text.="\n## $topic\n\n$line" }
    my @parsed=entries($d,$text);
    fail('unexpected line count') unless @parsed==@items+1 && grep {$_->{id} eq $id && $_->{topic} eq $topic} @parsed;
    atomic($file,$old,$text);
    print "SAVED $file $topic $msg [$id]\n";
    eval {cache_turns($table,$d,\@parsed);1} or warn "NOTE_SAVED_INDEX_PENDING $@";
    # A derived document error cannot roll back an already verified daily entry.
    unless ($back) {
        eval { project_view() if $kind =~ /^(?:决定|交付|更正|下一步|待核)$/; catch_up(2); 1 }
            or warn "NOTE_SAVED_REVIEW_PENDING $@";
    }
}
sub config {
    my $here=chars(getcwd());
    my $root=NFC(basename($here));
    $isd= -e '90_CROSS_COURSE/LOGBOOK/README.md' ? 1 : 0;
    my $name=$isd ? 'isd-logbook' : 'logbook';
    $book=$isd ? '90_CROSS_COURSE/LOGBOOK' : 'LOGBOOK';
    fail('ambiguous workspace') if $isd && -e 'LOGBOOK/README.md';
    fail('run the installed tool from its project root') unless chars($RealBin) eq "$here/.agents/skills/$name/scripts";
    my $guide=content("$book/README.md");
    my $version=$isd ? 'isd-logbook-v[12]' : 'logbook-v2';
    fail('project marker mismatch') unless NFC($guide) =~ /^<!-- $version root=\Q$root\E -->$/m;
    my $active=content('AGENTS.md');
    fail('not enabled by project rules') unless $active =~ /^<!-- \Q$name\E-v2 enabled -->$/m ||
        ($isd && $guide =~ /<!-- isd-logbook-v1 root=/ && $active =~ /isd-logbook/);
    if ($isd) {
        fail('missing handoff') unless -f safe_path('90_CROSS_COURSE/HANDOFF.md');
        $ENV{TZ}='Asia/Hong_Kong';
        tzset();
        for (split /\n/,content("$book/courses.tsv")) {
            next unless length;
            my ($c,$p,$s,$title,$focus)=split /\t/;
            fail('invalid course map') unless defined($focus) && $c =~ /^[A-Z][A-Z0-9]{2,14}$/ && $c !~ /^(?:PROJECT|HQ|GENERAL|SETUP)$/ && $p =~ /^[0-9]{2}_\Q$c\E_[A-Za-z0-9_]+$/ && $s =~ /^07_[a-z0-9_]+$/ && !$courses{$c};
            $courses{$c}=[$p,$s];
        }
        fail('no selected courses') unless keys %courses;
    }
    ($day,$time)=split / /, strftime('%Y-%m-%d %H:%M',localtime);
}
sub mode {
    my ($choice,@args)=@_;
    my $p="$book/MODE";
    lock_book('mode') if $choice ne 'show';
    my $old= -e safe_path($p) ? content($p) : undef;
    fail('invalid mode, skip logging') if defined $old && $old !~ /\A(?:ACTIVE|PAUSED)\n\z/;
    if ($choice eq 'show' && !@args) {
        print $old // "ACTIVE\n";
        return;
    }
    fail('mode show or mode pause|enable --confirmed') unless $choice =~ /^(pause|enable)$/ && @args==1 && $args[0] eq '--confirmed';
    my $new=$choice eq 'pause' ? "PAUSED\n" : "ACTIVE\n";
    atomic($p,$old,$new); print $new;
}
sub main {
    my @arg=map {chars($_)} @ARGV;
    my $op=shift(@arg) // 'help';
    if ($op eq 'skip') {print "SKIPPED\n";return}
    if ($op eq 'help') {
        print "Logbook 2.0 | note, backfill, recent, search, resume, refresh, review, due, catchup, reflect, memory, route, intake, task, doctor, mode, skip\n";
        return;
    }
    config();
    if ($op eq 'mode' && @arg) {return mode(@arg)}
    stop_if_paused();
    require "$RealBin/reviews.pl";
    require "$RealBin/files.pl";
    my ($d,$when,$back)=($day,$time,0);
    if ($op eq 'backfill') {
        ($d,$when,$op)=splice @arg,0,3;
        date_ok($d);
        fail('invalid backfill') unless defined($op) && $op eq 'note' && $when =~ /\A(?:[01]\d|2[0-3]):[0-5]\d\z/ && "$d $when" le "$day $time";
        $back=1;
    }
    if ($op eq 'note') { note($d,$when,$back,@arg) }
    elsif ($op eq 'recent' && @arg<=2) {recent(@arg)}
    elsif ($op eq 'search') {search(@arg)}
    elsif ($op eq 'route' || $op eq 'intake' || $op eq 'task') { file_action($op,@arg) }
    else { review_action($op,@arg) }
}
main();
