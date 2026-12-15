# Derived Markdown only. Input comes from the opted-in workspace's dated notes.
use strict;
use utf8;
use warnings;
use Time::Piece ();
our ($book,$day,$time,$isd);
sub add_days {
    my ($date,$n)=@_;
    return (Time::Piece->strptime($date,'%Y-%m-%d') + 86400*$n)->strftime('%Y-%m-%d');
}
sub range_for {
    my ($unit,$first,$last)=@_;
    date_ok($first);
    fail('future period') if $first gt $day;
    my ($start,$end);
    if ($unit eq 'week') {
        my $w=Time::Piece->strptime($first,'%Y-%m-%d')->strftime('%u');
        $start=add_days($first,1-$w);
        $end=add_days($start,6);
    } elsif ($unit eq 'month') {
        $start=substr($first,0,7).'-01';
        $end=add_days(substr(add_days($start,32),0,7).'-01',-1);
    } elsif ($unit eq 'term') {
        $start=$first; $end=date_ok($last);
        fail('bad range') if $end lt $start || $end gt $day;
    } else { fail('choose week, month or term') }
    my $key="$unit-$start".($unit eq 'term' ? "_$end" : '');
    return {start=>$start,end=>$end,unit=>$unit,key=>$key,file=>"$book/Reviews/$key.md"};
}
sub collect {
    my $range=shift;
    my @rows;
    for my $d (days()) {
        push @rows,entries($d) if $range->{start} le $d && $d le $range->{end};
    }
    return ordered(@rows);
}
sub range_stamp {
    my ($r,@days)=@_;
    return substr(hash(join "\n",($r->{end} ge $day ? 'preview' : 'closed'),
        map {$_.' '.file_stamp("$book/$_.md")} @days),0,20);
}
sub ref_line {
    my ($e,$prefix)=@_;
    my $task=$e->{task} ? " · \x60$e->{task}\x60" : '';
    my $s="- [$e->{date} $e->{time}]($prefix$e->{date}.md) · $e->{kind}$task · $e->{body}";
    if ($e->{ref}) {
        my $ref=$e->{ref};
        my $rel=($isd?'../../':'../').url($ref);
        $s.= -f safe_path($ref) ? " · [依据]($prefix$rel)" : " · 依据位置待核";
    }
    return "$s\n";
}
sub limited {
    my ($n,@items)=@_;
    splice(@items,$n) if @items>$n;
    return @items;
}
sub summary {
    my ($range,$save,$show,$extra)=@_;
    my @rows=collect($range);
    my $key=$range->{key};
    unless (@rows) { fail('nothing to distill') if $extra; print "EMPTY $key\n" if $show; return }
    my $stamp=substr(hash(join "\n",map {join "\t",@{$_}{qw(date topic line)}} @rows),0,20);
    my %titles=(week=>'周回顾',month=>'月度回顾',term=>'学期与项目复盘');
    my $date_end=$range->{end};
    my $status=$date_end ge $day ? " · 阶段预览，截至 $day" : '';
    my $body="# $titles{$range->{unit}} · $range->{start} 至 $date_end$status\n\n";
    $body.="共 ".scalar(@rows)." 条本地摘要。以下按主题摘取，未核项与意向保留原意。日期链接可回查，正式结论查原件。\n";
    my %ids=map {$_->{id}=>$_} @rows;
    fail('duplicate source IDs; investigate before synthesising') if keys(%ids)!=@rows;
    my $review="$book/Reviews";
    my $insight="$review/insights/$key-$stamp.md";
    if ($extra) {
        fail('stale review; read again') unless $extra eq $stamp;
        my @items=split /\n/,input(undef);
        fail('expected one to six cited insights') unless @items && @items<=6;
        my $text="## AI 提炼 · 供复核\n\n";
        for my $item (@items) {
            my ($refs,$point)=split /\t/,$item,2;
            my @refs=split /,/,$refs;
            fail('expected one to four IDs') unless @refs && @refs<=4;
            text_line($point,210);
            my (@links,%topics,%citations);
            for my $id (@refs) {
                check_id($id); my $r=$ids{$id};
                fail('unknown or preference source') unless $r && $r->{kind} ne '偏好';
                fail('repeated citation') if $citations{$id}++;
                $topics{$r->{topic}}=1;
                push @links, "[$r->{topic} $r->{date} $r->{time}](../../$r->{date}.md)";
            }
            fail('split distinct subjects into separate insights') if keys(%topics)>1;
            $text.='- '.escape_md($point).' · '.join(' · ',@links)."\n";
        }
        folder("$review/insights");
        if (-e safe_path($insight)) {
            fail('insight exists for these inputs; keep the original') unless managed_body(content($insight)) eq $text;
        } else {view($insight,$text)}
    }
    if (-e safe_path($insight)) {
        my $ins=managed_body(content($insight));
        $ins =~ s{\]\(\.\./\.\./}{](../}g;
        $body.="\n$ins";
    }
    my %topics;
    push @{$topics{$_->{topic}}},$_ for @rows;
    my $max=$range->{unit} eq 'term' ? 8 : 4;
    for my $t (sort keys %topics) {
        my @r=reverse @{$topics{$t}};
        $body.="\n## $t\n\n";
        my (@facts,@pending,@context,%seen);
        for my $row (@r) {
            my $kind=$row->{kind};
            next if $kind eq '偏好' || $seen{$kind."\t".$row->{task}."\t".$row->{body}}++;
            if ($kind =~ /^(决定|交付|更正)$/) { push @facts,$row }
            elsif ($kind =~ /^(待核|下一步)$/) {push @pending,$row}
            else {push @context,$row}
        }
        my @selection=(limited($max,@facts),limited(2,@pending),limited(@facts || @pending ? 1 : 2,@context));
        $body.=@selection ? join('',map {ref_line($_,'../')} @selection) : "只有偏好候选，留待本人复核。\n";
    }
    if ($range->{unit} eq 'month') {
        my @candidates=grep {$_->{kind} eq '偏好'} @rows;
        $body.="\n## 长期偏好候选\n\n只有本人明确选择后，偏好才进入本项目记忆。当前选择见 memory show。\n";
        $body.= @candidates ? join('',map {"\n- $_->{date} · $_->{body} · \x60$_->{id}\x60"} @candidates)."\n" : "\n本月没有候选。\n";
    }
    if ($range->{unit} eq 'term') {
        $body.="\n## 可回看的作品版本\n\n";
        my @samples=grep {$_->{kind} eq '交付' && $_->{ref}} reverse @rows;
        $body.= @samples ? join('',map {ref_line($_,'../')} limited(12,@samples)) : "没有附本地依据的交付记录。\n";
        $body.="\n展示前另核个人贡献、原件、老师或团队意见和使用许可。上面只是个人复盘线索。\n";
    }
    # Include all source IDs in the input signature even if the short view selects a subset.
    my %seen_dates=map {$_->{date}=>1} @rows;
    my $files=range_stamp($range,sort keys %seen_dates);
    $body.="\n<!-- input $stamp files $files -->\n";
    if ($save) {
        folder($review);
        my $state=view($range->{file},$body);
        print "$state $range->{file} ($stamp)\n";
    }
    if ($show) {
        print "$body\nSOURCE $stamp\n";
        # IDs remain out of the owner's short view, but an assistant can cite selected evidence.
        for my $e (limited(60,reverse @rows)) {
            next if $e->{kind} eq '偏好';
            print "$e->{id} $e->{date} $e->{topic} $e->{kind} $e->{body}\n";
        }
    }
}
sub due {
    my (%ranges,%by_date);
    for my $d (days()) {
        for my $unit (qw(week month)) {
            my $r=range_for($unit,$d);
            next if $r->{end} ge $day;
            my $name=$r->{key};
            $ranges{$name}=$r;
            push @{$by_date{$name}},$d;
        }
    }
    my @changed;
    for my $key (keys %ranges) {
        my $r=$ranges{$key};
        my $files=range_stamp($r,@{$by_date{$key}});
        push @changed,$r unless -f safe_path($r->{file}) &&
            content($r->{file}) =~ / files \Q$files\E -->\n\z/;
    }
    return sort {$a->{end} cmp $b->{end} || $a->{unit} cmp $b->{unit}} @changed;
}
sub catch_up {
    my $limit=shift;
    my @q=due();
    for my $r (limited($limit,@q)) {summary($r,1,0)}
    print "PENDING ",scalar(@q)-$limit,"\n" if @q>$limit;
}
sub changes {
    my ($topic,$task)=@_;
    my %latest;
    my @dates=days();
    # Bounded working view. Term reviews and direct lookups can still reach older days.
    for my $d (limited(60,reverse @dates)) {
        my @r=entries($d);
        for my $e (reverse ordered(@r)) {
            next if defined($topic) && $topic ne $e->{topic};
            next if defined($task) && $task ne $e->{task};
            next unless $e->{kind} =~ /^(决定|交付|更正|待核|下一步)$/;
            my $key=join '/', $e->{topic}, $e->{task},($e->{kind} =~ /^(待核|下一步)$/ ? 'open' : 'change');
            $latest{$key} //= $e;
        }
        last if keys(%latest)>=40;
    }
    return reverse ordered(map {$latest{$_}} sort keys %latest);
}
sub project_view {
    my @r=changes();
    my $body="# 项目速读\n\n最近 60 个有日志的日期中，按主题和任务显示最近的变化与待核线索，最多 12 条。核对实际版本再行动，旧待办可能已解决。\n\n";
    $body.= @r ? join('',map {my $s=ref_line($_,''); $s =~ s/^- /- **$_->{topic}** · /; $s} limited(12,@r)) : "尚无决定、交付或待核项。\n";
    my $state=view("$book/CURRENT.md",$body);
    print "$state $book/CURRENT.md\n";
}

sub memory {
    my ($action,@args)=@_;
    my $verify=defined $action && $action eq 'verify';
    $action='show' if $verify;
    my $history="$book/preferences.tsv";
    my $target="$book/MEMORY.md";
    fail('use memory show or memory approve|revoke DATE ID --confirmed') unless defined $action;
    if ($action ne 'show') {
        fail('requires explicit owner confirmation') unless $action =~ /^(approve|revoke)$/ && @args==3 && $args[2] eq '--confirmed';
        date_ok($args[0]); check_id($args[1]);
        lock_book();
    } elsif (@args) {fail('arguments')}
    my $old=-e safe_path($history) ? content($history) : undef;
    my %state;
    my $ledger=$old // '';
    for (split /\n/,$ledger) {
        my ($when,$type,$date,$id,$finger,$extra)=split /\t/;
        fail('malformed preference receipt') unless !defined($extra) && defined($finger) && $type =~ /^(approve|revoke)$/ && $finger =~ /^[a-f0-9]{64}$/ && $when =~ /^(\d{4}-\d\d-\d\d) (?:[01]\d|2[0-3]):[0-5]\d$/;
        date_ok($1);
        date_ok($date); check_id($id);
        $state{$id}=[$type,$date,$finger];
    }
    my $changed=0;
    if ($action ne 'show') {
        my ($date,$id)=@args;
        my ($e)=grep {$_->{id} eq $id && $_->{kind} eq '偏好'} entries($date);
        fail('only a preference candidate may be selected') unless $e;
        my $finger=hash($e->{line});
        my $prev=$state{$id};
        fail('cannot revoke absent preference') if !$prev && $action eq 'revoke';
        fail('changed source') if $prev && ($prev->[1] ne $date || $prev->[2] ne $finger);
        unless ($prev && $prev->[0] eq $action) {
            $ledger.=join("\t","$day $time",$action,$date,$id,$finger)."\n";
            $changed=1;
            $state{$id}=[$action,$date,$finger];
        }
    }
    my $text="# 本项目长期偏好\n\n仅列本人确认的本地偏好。撤回后保留旧日志和选择记录，不更改其他项目或平台的记忆。\n\n";
    my @active=sort grep {$state{$_}[0] eq 'approve'} keys %state;
    for my $id (@active) {
        my (undef,$date,$finger)=@{$state{$id}};
        my ($e)=grep {$_->{id} eq $id && $_->{kind} eq '偏好'} entries($date);
        fail('preference source changed') unless $e && hash($e->{line}) eq $finger;
        $text.="- $e->{body} · [确认依据]($date.md) · \x60$id\x60\n";
    }
    $text.="暂无确认项。\n" unless @active;
    if ($action eq 'show') {
        print $text unless $verify;
        my $stale=-e safe_path($target) ? managed_body(content($target)) ne $text : length($ledger)>0;
        fail('memory view inconsistent') if $verify && $stale;
        warn "MEMORY_VIEW_STALE\n" if $stale;
    } else {
        managed_body(content($target)) if -e safe_path($target);
        atomic($history,$old,$ledger) if $changed;
        my $s=view($target,$text); print "$s $target\n";
    }
}
sub audit {
    my ($count,$missing,%ids)=(0,0);
    for my $d (days()) {
        my @rows=entries($d);
        for my $e (@rows) {
            $count++; fail('duplicate turn key') if $ids{$e->{id}}++;
            $missing++ if $e->{ref} && !-f safe_path($e->{ref});
        }
    }
    for my $file (qw(CURRENT.md MEMORY.md turns.tsv)) {
        managed_body(content("$book/$file")) if -e safe_path("$book/$file");
    }
    if ($isd) {
        our %courses;
        for my $row (values %courses) {
            for my $name (qw(COURSE_CONTEXT.md SOURCE_INDEX.md ASSIGNMENT_TRACKER.md),"$row->[1]/README.md") {
                fail('missing course entry') unless -f safe_path("$row->[0]/$name");
            }
        }
    }
    if (-d safe_path("$book/Reviews")) {
        for my $sub ('','/insights') {
            my $folder=safe_path("$book/Reviews$sub");
            next unless -d $folder;
            opendir(my $h,$folder) or fail('missing view folder');
            for my $file (grep { /\.md\z/ } readdir($h)) {
                managed_body(content("$book/Reviews$sub/".chars($file)));
            }
            closedir($h);
        }
    }
    memory('verify');
    my @q=due();
    print "PROFILE ",($isd ? 'ISD' : 'GENERAL')," · ENTRIES $count · UNRESOLVED_REFS $missing · DUE ",scalar(@q),"\n";
    print "只核对本地记录，不代表已捕获全部对话或核实线上版本。\n";
}
sub review_action {
    my ($op,@a)=@_;
    if ($op eq 'memory') { return memory(@a) }
    if ($op eq 'doctor' && !@a) { return audit() }
    if ($op eq 'resume' && @a && @a<=2) {
        my $topic=validate_topic($a[0]);
        task_id($a[1]) if @a==2;
        my @list=changes(@a);
        print "项目变化与待核线索\n";
        print ref_line($_,'') for limited(4,@list);
        print "近期摘要\n";
        recent(@a);
        return;
    }
    if ($op eq 'refresh' && !@a) {lock_book(); project_view(); return}
    if ($op eq 'due' && !@a) {
        my @q=due();
        print @q ? join("\n",map {$_->{key}} @q)."\n" : "NOTHING_DUE\n";
        return;
    }
    if ($op eq 'catchup' && !@a) {lock_book(); catch_up(12); return}
    if ($op eq 'review' || $op eq 'reflect') {
        my $save=$op eq 'reflect';
        if (!$save && @a && $a[-1] eq '--save') {pop @a; $save=1}
        my $stamp;
        if ($op eq 'reflect') {
            $stamp=pop @a;
            fail('missing review fingerprint') unless defined($stamp) && $stamp =~ /^[a-f0-9]{20}$/;
        }
        fail('review week|month YYYY-MM-DD or term START END') unless @a && @a==($a[0] eq 'term'?3:2);
        my $r=range_for(@a);
        lock_book() if $save;
        return summary($r,$save,!$save,$stamp);
    }
    fail('unknown command or arguments; run help');
}
1;
