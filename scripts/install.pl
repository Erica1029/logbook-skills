#!/usr/bin/perl
# Offline bootstrap for the unpacked Mac edition. Creates a local project, never a global hook.
use strict;
use warnings;
use utf8;
use Encode qw(encode decode FB_CROAK);
use Fcntl qw(:DEFAULT);
use File::Basename qw(basename dirname);
use FindBin qw($RealBin);
use Cwd qw(abs_path);
use Digest::SHA qw(sha256_hex);
use Unicode::Normalize qw(NFC);
use Getopt::Long qw(GetOptions);
use Time::Piece ();
use JSON::PP ();
binmode STDOUT, ':encoding(UTF-8)';
binmode STDERR, ':encoding(UTF-8)';
umask 0077;
$|=1;
sub stop { die "STOP · $_[0]\n" }
sub b {encode('UTF-8',$_[0])}
sub u {my $v=shift; decode('UTF-8',$v,FB_CROAK)}
sub read_text {
    my $p=b(shift);
    stop('invalid input file') if -l $p || !-f $p || -s $p>500000 || (stat $p)[3]!=1;
    sysopen(my $h,$p,O_RDONLY|O_NOFOLLOW) or stop('file unreadable');
    binmode $h;
    local $/;
    return u(scalar(<$h>) // '');
}
sub prompt {
    print "$_[0] ";
    my $s=<STDIN>;
    stop('no input, cancelled') unless defined $s;
    $s=u($s); $s =~ s/^\s+|\s+$//g;
    exit 0 if $s eq ':q';
    return $s;
}
sub grouped {
    my $raw=shift;
    return split /[,\s，、]+/,uc $raw;
}
my ($dest,$codes,$interactive,$list,$attach,$help,$verify,$assistant,$open_codex);
Getopt::Long::Configure(qw(no_auto_abbrev no_ignore_case));
GetOptions('dest=s'=>\$dest,'courses=s'=>\$codes,'interactive'=>\$interactive,'list'=>\$list,
           'assistant'=>\$assistant,'open-codex'=>\$open_codex,
           'attach'=>\$attach,'help'=>\$help,'verify'=>\$verify) or stop('invalid flags');
stop('unexpected arguments') if @ARGV;
if ($help) {
    print "Assistant setup: install.pl --assistant [--dest /absolute/new/folder] [--courses SD5512,SD5532] [--open-codex]\n";
    print "--list for the ISD catalog. --verify to inspect contents. --attach for an existing general project only.\n"; exit;
}
stop('use --open-codex only with --assistant') if $open_codex && !$assistant;
stop('assistant setup requires a new or empty project') if $assistant && ($interactive || $list || $attach || $verify);
chdir($RealBin) or stop('missing installer');
my $isd= -d 'isd-logbook' ? 1 : 0;
my $name=$isd ? 'isd-logbook' : 'logbook';
my $label=$isd ? 'ISD Logbook' : 'Logbook';
my $version=$isd ? '2.2.0' : '2.1.0';
my $cross='90_CROSS_COURSE';
my $book=$isd ? "$cross/LOGBOOK" : 'LOGBOOK';
my $kit=".agents/skills/$name";
my @skill=qw(SKILL.md agents/openai.yaml references/guide.md scripts/logbook.pl scripts/reviews.pl scripts/files.pl);
my @bundle=('install.pl','README.md','project-rules.md','log-guide.md',map {"$name/$_"} @skill);
push @bundle, qw(subjects.tsv Choose-Courses.html chat-titles.tsv Chat-Titles.html) if $isd;
stop('invalid package') if -d 'logbook' && $isd;
my %files;
my %pins;
for (split /\n/,read_text('CHECKSUMS.txt')) {
    my ($sum,$file)=/^([a-f0-9]{64})  ([a-zA-Z0-9_.\-\/]+)$/;
    stop('invalid checksums') if !$file || $pins{$file};
    $pins{$file}=$sum;
}
for my $p (@bundle) {
    my $cur='';
    for (split '/',$p) { $cur.=($cur?'/':'').$_;stop('unexpected link in package') if -l b($cur) }
    $files{$p}=read_text($p);
    stop("package verification failed · $p") unless ($pins{$p}//'') eq sha256_hex(b($files{$p}));
}
stop('unexpected manifest') if scalar keys(%pins) != @bundle;
stop('incompatible options') if (!$isd && ($list || defined $codes)) || ($attach && $isd) ||
    ($interactive && (defined($dest) || defined($codes) || $attach)) || ($list && (defined($dest) || $interactive));
my (%rows,@all,@selected,%term,%title_by_code);
my @default=qw(SD5512 SD5514 SD5532 SD5538);
if ($isd) {
    for my $line (split /\n/,$files{'subjects.tsv'}) {
        my ($sem,$code,$p,$s,$title,$focus)=split /\t/,$line;
        stop('invalid subject') unless $focus && $title && $sem =~ /^[123]$/ && !$rows{$code} &&
            $code =~ /^(?:SD[0-9]{4}|ABCT5T01)$/ && $p =~ /^[0-9]{2}_\Q$code\E_[A-Za-z0-9_]+$/ && $s =~ /^07_[a-z0-9_]+$/;
        $rows{$code}=[$code,$p,$s,$title,$focus]; $term{$code}=$sem; push @all,$code;
    }
    # Keep chat aliases separate from academic titles and the installed course schema.
    for my $line (split /\n/,$files{'chat-titles.tsv'}) {
        my ($code,$emoji,$alias)=split /\t/,$line,-1;
        stop('invalid chat title') unless defined($alias) && $line eq "$code\t$emoji\t$alias" &&
            ($term{$code}//'') eq '2' && !exists($title_by_code{$code}) &&
            $emoji =~ /^\p{So}\x{FE0F}?$/ && $alias =~ /^[A-Za-z][A-Za-z -]{0,29}$/;
        $title_by_code{$code}="$emoji $code $alias";
    }
    for my $code (@all) {
        stop('missing semester 2 title') if $term{$code} eq '2' && !$title_by_code{$code};
        $title_by_code{$code} //= "📚 $code $rows{$code}[3]";
    }
    my $slots=()=$files{'Chat-Titles.html'} =~ m{/\* CHAT_CATALOG \*/\[\]}g;
    stop('invalid title picker') unless $slots==1;
}
if ($verify) {print "VERIFIED $label $version\n";exit}
sub catalog {
    print "\n2026/27 · 计划参考 / Planning only\n";
    my $prev=0;
    for my $i (0..$#all) {
        my $c=$all[$i]; my $sem=$term{$c};
        if ($prev!=$sem) {print "\nSemester $sem\n"; $prev=$sem}
        printf "%2d   %-9s %s\n",$i+1,$c,$rows{$c}[3];
    }
}
if ($list) {catalog();exit}
my $default_folder=$isd ? 'ISD_2027_Spring' : 'My_Logbook';
if ($assistant && !defined($dest)) {
    my $home=$ENV{HOME};
    stop('no local home, choose a specific folder') unless defined($home) && $home =~ m{^/} && -d $home;
    my $real=abs_path($home);
    stop('invalid home, choose a specific folder') unless $real && $real ne '/';
    $dest="$real/$default_folder";
}
if ($interactive) {
    print "\n$label  $version  /  Mac\n\n只在新文件夹开启。允许的本机 Codex 对话每轮留一两句，私密和只读跳过。\n";
    print "New folder only. Short local summaries in participating Codex chats. No uploads. Type :q to cancel.\n";
    if ($isd) {
        catalog();
        $codes=b(prompt("\n选择序号或课号，用空格分隔。回车使用示例 / Choose codes or numbers. Default [@default]"));
    }
    my $folder=$default_folder;
    my $input=prompt("\n新文件夹名 / New folder inside Home [$folder]");
    $folder=$input if length($input);
    stop('use a simple folder name') if $folder =~ m{/};
    $dest=($ENV{HOME}//'').'/'.b($folder);
    print "\n".u($dest)."\n";
    my $yes=prompt('确认启用 / Press Return to start, :q to cancel.');
    stop('cancelled') if length $yes;
}
if ($isd) {
    my %seen;
    stop('empty selection') if defined($codes) && !length($codes);
    my @req=defined($codes) ? grouped(u($codes)) : @default;
    for my $c (@req) {
        $c=$all[$c-1] if $c =~ /^\d{1,2}$/ && $c>=1 && $c<=@all;
        stop('unknown code · see --list') unless exists $rows{$c};
        push @selected,$c unless $seen{$c}++;
    }
    stop('empty selection') unless @selected;
}
stop('select a project with --dest or use --assistant') unless defined $dest;
$dest=u($dest);
$dest =~ s{/$}{};
my $raw_leaf=basename($dest);
my $leaf=NFC($raw_leaf);
stop('unsafe root name') unless $dest =~ m{^/} && $dest !~ m{[\p{C}]|//|/\.\.?/} &&
    $leaf =~ /\A[\p{L}\p{N}][\p{L}\p{M}\p{N} ._()-]{0,89}\z/ && $leaf !~ /--|[. ]$/;
my $parent=abs_path(b(dirname($dest)));
stop('parent must be an existing folder') unless $parent && -d $parent && $parent ne '/';
$dest=u($parent).'/'.$raw_leaf;
stop('unsupported destination') if -l b($dest) || $dest =~ /\p{C}/;
if (-e b($dest)) {
    my $actual=abs_path(b($dest));
    stop('unavailable destination') unless defined($actual);
    $dest=u($actual);
    $leaf=NFC(basename($dest));
    if (defined($ENV{HOME}) && -d $ENV{HOME}) {
        my @h=stat($ENV{HOME});
        my @d=stat($actual);
        stop('cannot install into the home directory') if @h && @d && $h[0]==$d[0] && $h[1]==$d[1];
    }
}
stop('choose a project separate from the installer') if index($dest.'/',u($RealBin).'/')==0;
my $marker="<!-- $name-v2 root=$leaf -->";
my $active="<!-- $name-v2 enabled -->";
my $header="# $label\n\n";
my $source_table="| 文件 | 来源 | 周次 | 保存日期 | 阅读范围与版本 |\n| --- | --- | --- | --- | --- |\n";
my (%output,@dirs);
sub stage {
    my ($p,$s)=@_;
    stop('duplicate target') if exists $output{$p};
    $output{$p}=$s;
}
for (@skill) {stage("$kit/$_",$files{"$name/$_"})}
stage("$book/README.md","$marker\n".$files{'log-guide.md'});
my $rules="$active\n".$files{'project-rules.md'};
my $ignore="# Local ledger and unshared material\n/$book/\n/00_INBOX/\n";
push @dirs,'00_INBOX';
if ($isd) {
    stage("$book/courses.tsv",join('',map {join("\t",@{$rows{$_}})."\n"} @selected));
    # Build local copy helpers only. The installer never creates or edits chats.
    my %chosen=map {$_=>1} @selected;
    my @picker=map { +{code=>$_, title=>$title_by_code{$_}, name=>$rows{$_}[3],
                       selected=>($chosen{$_} ? JSON::PP::true : JSON::PP::false)} }
               (@selected, grep { $term{$_} eq '2' && !$chosen{$_} } @all);
    my $json=JSON::PP->new->canonical->ascii->encode(\@picker);
    $json =~ s/</\\u003c/g;
    my $page=$files{'Chat-Titles.html'};
    $page =~ s{/\* CHAT_CATALOG \*/\[\]}{$json};
    stage("$cross/CHAT_TITLES.html",$page);
    my $titles="# 课程聊天 · Course chats\n\n[复制标题或建聊指令](CHAT_TITLES.html) · [课程导航](KNOWLEDGE_INDEX.md)\n\n".
        "以下是所选课程的建议标题。侧栏是否已创建，请在 Codex 中核对。\n\n".
        "| 聊天标题 | 课程全名 |\n| --- | --- |\n".
        join('',map {"| $title_by_code{$_} | [$rows{$_}[3]](../$rows{$_}[1]/COURSE_CONTEXT.md) |\n"} @selected).
        "\n在本项目中可以说「按本表为每门课各建一个聊天，已有同课号就跳过，不改名」。若客户端不支持，请手动新建并粘贴标题。\n";
    stage("$cross/CHAT_TITLES.md",$titles);
    push @dirs,qw(01_ADMIN/programme 01_ADMIN/timetable 01_ADMIN/school_notices);
    my $nav="# 课程导航 · 2026/27\n\n[课程聊天标题](CHAT_TITLES.md) · [一键复制](CHAT_TITLES.html)\n\n只表示工作目录选择。正式注册、上课时间和地点以当前 eStudent 为准。\n\n";
    for my $code (@selected) {
        my (undef,$p,$s,$title,$focus)=@{$rows{$code}};
        $nav.="- [$code · $title](../$p/COURSE_CONTEXT.md) · [任务](../$p/ASSIGNMENT_TRACKER.md) · [依据](../$p/SOURCE_INDEX.md) · [专项](../$p/$s/README.md)\n";
        push @dirs,map {"$p/$_"} (qw(01_syllabus 02_lectures 03_readings 04_notes 05_assignments 06_group_project 99_archive),$s);
        stage("$p/COURSE_CONTEXT.md","# $code · $title\n\n## CURRENT_STATE\n\n计划目录。注册与教学安排尚未核实。\n\n[任务](ASSIGNMENT_TRACKER.md) · [来源](SOURCE_INDEX.md) · [专项记录]($s/README.md)\n\n".
            "## 课堂与要求\n\n依当期教学材料记录教师、学习目标、课表、周计划、评估结构和 AI 使用限制。\n\n".
            "## 项目与协作\n\n只记已核实的小组决定和个人贡献，待确认事项分开列出。\n\n## 作品集线索\n\n先核实许可和个人分工。\n");
        stage("$p/ASSIGNMENT_TRACKER.md","# $code · 任务\n\n| Assignment | Type | Weight | Deadline | Status | Source | Notes |\n| --- | --- | --- | --- | --- | --- | --- |\n");
        stage("$p/SOURCE_INDEX.md","# $code · 来源\n\n$source_table");
        stage("$p/$s/README.md","# $code · 专项记录\n\n建议保留$focus。具体交付要求以当期公布的资料为准。\n\n组作和汇报沿用原来的画布结构。每个已核版本只需一个可追溯的相对路径或获准的节点标识。\n");
    }
    stage("$cross/KNOWLEDGE_INDEX.md",$nav);
    stage("$cross/MASTER_DEADLINES.md","# 已确认期限\n\n| Date | Course | Deliverable | Weight | Status | Source |\n| --- | --- | --- | --- | --- | --- |\n");
    stage("$cross/HANDOFF.md","# 学期交接\n\n[课程导航](KNOWLEDGE_INDEX.md) · [期限](MASTER_DEADLINES.md) · [日志](LOGBOOK/README.md)\n\n更新时只留已核版本、证据路径和未决问题。普通讨论留在日志。\n");
    stage("01_ADMIN/timetable/CURRENT_TIMETABLE.md","# 当前课表\n\n| 课号 | 注册状态 | 日期与周次 | 时间 | 地点 | 依据 |\n| --- | --- | --- | --- | --- | --- |\n");
    stage('README.md',$header."[课程聊天标题]($cross/CHAT_TITLES.md) · [复制标题或建聊指令]($cross/CHAT_TITLES.html)\n\n在本机 Codex 打开本目录，说「选一门课，带我接上次的进度」。优先读[课程目录]($cross/KNOWLEDGE_INDEX.md)、[本地日志]($book/README.md)与[交接]($cross/HANDOFF.md)。\n\n仅作个人规划，未连接学校系统。保护个人与受限资料，避免分享工作目录。\n");
    $ignore.="/01_ADMIN/\n/$cross/\n".join('',map {"/$rows{$_}[1]/\n"} @selected);
} else {
    push @dirs,qw(01_SOURCES 02_NOTES 03_WORK 04_OUTPUTS 99_ARCHIVE);
    stage('SOURCE_INDEX.md',"# Sources · 依据\n\n$source_table");
    stage('HANDOFF.md',"# 项目交接\n\n只记核实过的成果、具体依据、待核问题和下一步。回看讨论请查[本地日志](LOGBOOK/README.md)。\n");
    stage('README.md',$header."在本机 Codex 打开这个目录。说「接上次的项目，先核一下来源」。\n\n[使用方式](LOGBOOK/README.md) · [交接](HANDOFF.md) · [资料](SOURCE_INDEX.md)\n\n这是个人工作目录。不要将整份目录上传或分享。\n") unless $attach;
    $ignore.="/01_SOURCES/\n/02_NOTES/\n/03_WORK/\n/04_OUTPUTS/\n/99_ARCHIVE/\n/SOURCE_INDEX.md\n/HANDOFF.md\n";
}
# Only open the verified root, never a download folder, an arbitrary URI or a prompt.
# The assistant checks the resulting local chat separately. A successful open request
# is not proof of a pinned project or a successfully loaded skill.
sub local_check {
    my @args=@_;
    open(my $pipe,'-|',$^X,"$kit/scripts/logbook.pl",@args) or stop('cannot check installed skill');
    local $/;
    my $out=<$pipe>;
    close($pipe) or stop("project check failed · $dest");
    return u($out // '');
}
sub assistant_result {
    my ($state)=@_;
    my $profile=$isd ? 'ISD' : 'GENERAL';
    my $mode=local_check('mode','show');
    chomp($mode);
    stop('unexpected log mode') unless $mode eq 'ACTIVE' || $mode eq 'PAUSED';
    my %result=(status=>$state, project=>$dest, profile=>$profile, mode=>$mode,
                courses=>\@selected, open=>'NOT_REQUESTED', version=>$version);
    if ($isd && $mode eq 'ACTIVE') {
        $result{chat_titles}=[map {$title_by_code{$_}} @selected];
        # A previous install can be compatible but lack the optional pages.
        $result{chat_files}=[map {"$cross/CHAT_TITLES.$_"} qw(md html)] if $state eq 'INSTALLED';
    }
    if ($mode eq 'ACTIVE' && $state eq 'INSTALLED') {
        my $health=local_check('doctor');
        stop('new project health check failed') unless $health =~ /^PROFILE \Q$profile\E · ENTRIES 0 · UNRESOLVED_REFS 0 · DUE 0$/m;
        $result{verified}='EMPTY_PROJECT';
        if ($open_codex) {
            my $encoded=b($dest);
            $encoded =~ s/([^A-Za-z0-9._~-])/sprintf("%%%02X",ord($1))/ge;
            my $link="codex://threads/new?path=$encoded";
            $result{open}=($^O eq 'darwin' && -x '/usr/bin/open' &&
                system('/usr/bin/open',$link)==0) ? 'REQUESTED' : 'SELECT_FOLDER';
        }
    } else {
        $result{verified}='EXISTING_RULES';
        $result{open}='SKIPPED' if $open_codex;
    }
    print JSON::PP->new->canonical->encode(\%result),"\n";
}
my (%append,%before);
my $existing=-e b($dest);
stop('target must already exist for --attach') if $attach && !$existing;
if ($existing) {
    stop('not a project directory') unless -d b($dest);
    chdir(b($dest)) or stop('project unavailable');
    for my $p ('.agents','.agents/skills',$kit,$book,$cross,"$cross/LOGBOOK","$kit/scripts","$kit/agents","$kit/references") {
        stop("unsafe target · $p") if -l b($p);
    }
    if ($attach) {
        for my $p ('.agents','.agents/skills') {
            stop("expected a directory · $p") if -e $p && !-d $p;
        }
    }
    if (-e b("$book/README.md")) {
        my $guide=read_text("$book/README.md");
        stop('existing project kept intact · check version and folder') unless NFC($guide) =~ /^\Q$marker\E$/m && index(read_text('AGENTS.md'),$active)>=0;
        for (@skill) {stop('local version differs · no changes') unless read_text("$kit/$_") eq $output{"$kit/$_"}}
        stop('different selection · use a new folder, no changes') if $isd && read_text("$book/courses.tsv") ne $output{"$book/courses.tsv"};
        if ($assistant) {assistant_result('UNCHANGED')} else {print "UNCHANGED $dest\n"}
        exit;
    }
    if (!$attach) {
        opendir(my $dh,'.') or stop('folder unavailable');
        my @other=grep {$_ ne '.' && $_ ne '..' &&
            !($_ eq '.DS_Store' && !-l $_ && -f $_ && (stat $_)[3]==1)} readdir($dh);
        stop('destination is not empty · choose a new folder') if @other;
        closedir($dh);
    } else {
        stop('another edition or local log folder already exists') if -e b($book) || -e b($kit) || -e "$cross/LOGBOOK" || -e '.agents/skills/isd-logbook';
        for my $p (@dirs, 'SOURCE_INDEX.md') {
            stop("reserved folder or file in use · $p") if -e b($p) || -l b($p);
        }
        if (-e 'HANDOFF.md') {
            stop('unsafe handoff') unless -f 'HANDOFF.md' && !-l 'HANDOFF.md';
            delete $output{'HANDOFF.md'};
        }
    }
} else {
    mkdir(b($dest),0700) or stop("new directory unavailable · $dest · $!");
    chdir(b($dest)) or stop('cannot enter folder');
}
for my $path ('AGENTS.md','.gitignore') {
    my $text=$path eq 'AGENTS.md' ? $rules : $ignore;
    if ($attach && -e $path) {
        my $existing=read_text($path);
        stop('possible prior setup · no changes') if $existing =~ /logbook-v[0-9]|isd-logbook/i;
        $before{$path}=$existing;
        $append{$path}="\n\n".$text;
    } else {stage($path,$text)}
}
sub ensure_dir {
    my $cur='';
    for (split '/',shift) {
        next if $_ eq '.';
        $cur.=($cur?'/':'').$_;
        my $p=b($cur);
        stop('unexpected symlink') if -l $p;
        next if -d $p;
        mkdir($p,0700) or stop("cannot create · $cur · $!");
    }
}
for my $p (keys %output) {stop("target occupied · $p") if -l b($p) || -e b($p)}
# Detect protected skill paths before populating any course folders.
ensure_dir($kit);
stop("project skill folder is not writable · $kit") unless -w b($kit) && -w '.';
for my $d (@dirs) {ensure_dir($d)}
sub save {
    my $p=shift;
    ensure_dir(dirname($p));
    my $extra=exists $append{$p};
    if ($extra) {stop('project changed') unless read_text($p) eq $before{$p}}
    my $flags=O_WRONLY|O_NOFOLLOW|($extra ? O_APPEND : O_CREAT|O_EXCL);
    sysopen(my $h,b($p),$flags,0600) or stop("cannot write · $p");
    binmode $h;
    my $body=$extra ? $append{$p} : $output{$p};
    print {$h} b($body) or stop("write failure · $p");
    close $h or stop("close failure · $p");
    stop("readback failed · $p") unless read_text($p) eq (($before{$p}//'').$body);
}
save('.gitignore');
for my $p (sort keys %output) {save($p) unless $p eq 'AGENTS.md' || $p eq '.gitignore'}
save('AGENTS.md');
if ($assistant) {assistant_result('INSTALLED'); exit}
print "\nINSTALLED $label $version\n$dest\n";
print "课程选择 / Planning only · @selected\n" if $isd;
print join("\n",map {$title_by_code{$_}} @selected),"\n" if $isd;
print "在 Codex 中打开此目录，开启本地新聊天。Open this folder in Codex and start a local chat.\n";
print "试试 / Try   \$$name  帮我熟悉这里，以后从哪儿接着做？\n";
