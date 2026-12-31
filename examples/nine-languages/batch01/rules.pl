use strict;use warnings FATAL=>'all';use Kit;
use constant M=>1000000;
sub rows {my($x,$n)=@_;map {[arity($_,$n)]} lst($x)}
sub sample {my @r=rows(@_);need(@r>=1&&@r<=1000);@r}
sub names {my @s=map {str($_)} lst($_[0]);uniq(@s);@s}
sub ids {uniq(map {str($_->[0])} @_)}
sub mean {@_?total(@_)/@_:undef}
sub gap {my($p,$q)=@_;@$p&&@$q?R(mean(@$p)-mean(@$q)):undef}
sub arcs {my($x,$dir)=@_;my %s;for(rows($x,2)){my($p,$q)=map {str($_)} @$_;need($p ne $q);($p,$q)=($q,$p) if !$dir&&$p gt $q;$s{length($p).":$p$q"}=[$p,$q]}\%s}
sub top {my($x,$k)=@_;my $n=len($x);my @deg=(0)x$n;
 for my $i(0..$n-1){my @r=lst(at($x,$i));need(@r<=5);my @j=map {count($_,$n-1)} @r;uniq(@j);for(@j){need($_!=$i);$deg[$_]++}}
 grep {my $d=$deg[$_];my %up=map {$_=>1} grep {$_>$d} @deg;$d&&keys(%up)<$k} 0..$n-1}
my %rule=(
C07=>sub{my($c,$f,$rows,$w)=arity(shift,4);my %city=map {$_=>1} names($c);my $z=str($f);my $wide=flag($w);need($city{$z});my($in,$out)=(0,0);
 for(rows($rows,4)){my($s,$t,$head,$n)=(str($_->[0]),str($_->[1]),flag($_->[2]),count($_->[3]));
  next if !$head||$s eq $t||!$wide&&!($city{$s}&&$city{$t});
  $in+=$n if $t eq $z;$out+=$n if $s eq $z;need($in<=Kit::MAX&&$out<=Kit::MAX)}
 O(inbound=>I($in),outbound=>I($out),net=>I($in-$out))},
C09=>sub{my($n,$m,$h)=map {count($_,M)} arity(shift,3);need($n>0&&$m<=$n&&$h<=$n);my $rest=$n-$m;[ratio($h>$m?$h-$m:0,$rest),ratio($h<$rest?$h:$rest,$rest)]},
F06=>sub{my($a,$b)=arity(shift,2);my $p=arcs($a,0);return O(eligible=>I(scalar keys %$p),closed=>undef) if isnull($b);
 my $q=arcs($b,0);O(eligible=>I(scalar keys %$p),closed=>I(scalar grep {$q->{$_}} keys %$p))},
R05=>sub{my($a)=arity(shift,1);my($s,$p,$j)=(0,0,0);for(rows($a,4)){my $k=bit($_->[0])+bit($_->[1])+(count($_->[2],9)>=3)>=2?1:0;my $h=bit($_->[3]);$s+=$k;$p+=$h;$j+=$k*$h}
 O(strong=>I($s),providers=>I($p),joint=>I($j),helpGivenStrong=>ratio($j,$s),strongGivenHelp=>ratio($j,$p))},
F10=>sub{my($a,$g)=arity(shift,2);my $got=bit($g);my @r=rows($a,3);ids(@r);my($w,$can)=(0,0);for(@r){my($u,$v)=(bit($_->[1]),bit($_->[2]));$w+=$u;$can||=$u&&$v}
 O(willing=>I($w),feasible=>B($can),received=>B($got),unlisted=>B($got&&!$can))},
F11=>sub{my($list,$u)=arity(shift,2);my @r=rows($list,2);ids(@r);my %s=map {str($_->[0])=>count($_->[1],100)} @r;my($top)=sort {$b<=>$a} values %s;
 my $used=isnull($u)?undef:str($u);need(!defined $used||exists $s{$used});O(reachable=>I($top),mobilized=>defined $used?I($s{$used}):undef)},
F12=>sub{my($a)=arity(shift,1);my %g=map {$_=>[]} qw(formal low high);for(rows($a,2)){my $k=str($_->[0]);need(exists $g{$k});push @{$g{$k}},count($_->[1],100)}
 O(between=>gap([@{$g{low}},@{$g{high}}],$g{formal}),within=>gap($g{high},$g{low}))},
F17=>sub{my($a)=arity(shift,1);my @r=map {[map {bit($_)} @$_]} rows($a,2);
 O(n=>I(scalar @r),local=>I(total(map {$_->[0]} @r)),across=>I(total(map {$_->[1]} @r)),joint=>I(total(map {$_->[0]*$_->[1]} @r)))},
R13=>sub{my @w=map {my @r=rows($_,3);need(@r<=5);ids(@r);+{map {$_->[0]{v}=>[bit($_->[1]),bit($_->[2])]} @r}} arity(shift,2);my($p,$q)=@w;
 my @both=grep {$q->{$_}} keys %$p;my @moved=grep {$p->{$_}[0]!=$q->{$_}[0]} @both;my @told=grep {$p->{$_}[0]==$q->{$_}[0]&&$p->{$_}[1]!=$q->{$_}[1]} @both;
 O(reports=>[map {I(total(map {$_->[1]} values %$_))} @w],exits=>I(keys(%$p)-@both),entries=>I(keys(%$q)-@both),behavior=>I(scalar @moved),reportsOnly=>I(scalar @told))},
R07=>sub{my($a)=arity(shift,1);my @e=map {str($_)} lst($a);my(%s,$due);$due=0;
 for(@e){need(!$s{end}&&/\A(?:A>B|B>A|close|time|promise|withdraw|end)\z/);$s{$_}=1;$due+=($_ eq 'promise')-($_ eq 'withdraw');need($due>=0)}
 O(phases=>[map {S($_)} @e],reciprocal=>B($s{'A>B'}&&$s{'B>A'}),intensive=>B($s{close}&&$s{time}),endpoint=>S($s{end}?'observed':'censored'))},
R22=>sub{my($g,$a,$b)=arity(shift,3);my $ego=str($g);my $r=arcs($a,1);my $s=arcs($b,1);
 O(outgoing=>I(scalar grep {$_->[0] eq $ego} values %$r),incoming=>I(scalar grep {$_->[1] eq $ego} values %$r),added=>I(scalar grep {!$r->{$_}} keys %$s),omitted=>I(scalar grep {!$s->{$_}} keys %$r))},
R03=>sub{my($g,$b)=arity(shift,2);my $ego=str($g);my @a=map {str($_)} lst($b);my $n=@a;need($n<=5);my $t=0;for my $i(0..$#a){$t+=grep {$a[$_] ne $a[$i]} 0..$i-1}
 O(egoDifference=>ratio(scalar(grep {$_ ne $ego} @a),$n),pairDifference=>ratio($t,$n*($n-1)/2))},
F15=>sub{my @s=map {[names($_)]} arity(shift,4);my($all,$pre,$post,$told)=map {my %h=map {$_=>1} @$_;\%h} @s;need($all->{$_}) for map {@$_} @s;
 my @c=grep {!$pre->{$_}&&$post->{$_}} @{$s[0]};my $n=@{$s[0]};O(openBefore=>I($n-@{$s[1]}),openAfter=>I($n-@{$s[2]}),closed=>I(scalar @c),introducedAndClosed=>I(scalar grep {$told->{$_}} @c))},
C01=>sub{my @v=arity(shift,5);my($b,$c,$lo,$hi)=map {real($_)} @v[0..3];my $lag=count($v[4]);need(0<=$lo&&$lo<$hi&&$c<=0);return undef if $lag!=1;
 my($l,$r)=map {$b+2*$c*$_}($lo,$hi);S($l>0?$r<0?'interior peak':'increasing':$r<0?'decreasing':'flat')},
C02=>sub{my($a,$hist,$cur,$pp,$ww,$dd)=arity(shift,6);my $z=str($a);my @now=names($cur);my($p,$w,$d)=(count($pp),count($ww),flag($dd));my($at)=grep {$now[$_] eq $z} 0..$#now;need(defined $at&&$p<@now);my $in=0;
 for(rows($hist,2)){my $y=count($_->[0]);my @c=names($_->[1]);my($i)=grep {$c[$_] eq $z} 0..$#c;$in+=$#c-$i if $y>=1&&$y<=5&&defined $i}
 O(incoming=>I($in),eligible=>B($at<10),teamLogOdds=>$at<10?R((163*$p+359*$w+1224*$d)/1000):undef)},
C04=>sub{my($a,$t)=arity(shift,2);my @r=rows($a,2);ids(@r);my $s=0;for(@r){if(isnull($_->[1])){undef $s}else{my $k=count($_->[1],4);need($k>=1);$s+=$k if defined $s}}
 my @t=map {flag($_)} lst($t);my($stop)=grep {!$t[$_]} 0..$#t;O(n=>I(scalar @r),score=>I($s),relativeHazard=>defined $s?R(exp(-0.103*$s)):undef,time=>I(defined $stop?$stop+1:scalar @t),event=>B(defined $stop))},
C05=>sub{my($a,$b,$k)=arity(shift,3);$k=count($k);need($k>0&&len($a)==len($b));my @p=top($a,$k);my @q=top($b,$k);my %q=map {$_=>1} @q;O(study=>[map {I($_)} @p],friendship=>[map {I($_)} @q],overlap=>[map {I($_)} grep {$q{$_}} @p])},
C06=>sub{my($a,$t)=arity(shift,2);my $n=len($a);my $cut=count($t);need($cut>0);my @m=map {[map {count($_)} @$_]} rows($a,$n);need($m[$_][$_]==0) for 0..$n-1;
 [map {my $j=$_;my $s=0;for(@m){$s+=$_->[$j];need($s<=Kit::MAX)}my @from=grep {$m[$_][$j]>=$cut} 0..$n-1;
  my $p=0;for my $i(@from){$p+=grep {$_!=$j&&$m[$_][$i]>=$cut} 0..$n-1}O(students=>I($s),origins=>I(scalar @from),paths=>I($p))} 0..$n-1]},
C23=>sub{my($a,$b,$c)=arity(shift,3);my($n,$k)=(count($b,M),count($c,M));need($k<=$n);my @r=map {[map {bit($_)} @$_]} sample($a,2);[R(mean(map {$_->[0]} @r)),R(mean(map {$_->[1]} @r)),ratio($k,$n)]},
C10=>sub{my($a,$b,$c)=arity(shift,3);my $cut=count($b,M);my($u,$v)=map {real($_)} arity($c,2);need(abs($u)<=10&&abs($v)<=10);my @w=(0,0,0);
 for(sample($a,3)){my($n,$g,$k)=(count($_->[0],M),str($_->[1]),count($_->[2],M));need($k>0&&$g=~/\A[SD]{3}\z/);$w[$n<$cut?2:$g eq 'SSS'?0:$g eq 'DDD'?1:2]+=$k}
 my $t=total(@w);[[map {ratio($_,$t)} @w],[R(-0.151*$u),R(-0.053*$v)]]},
C12=>sub{my($a,$b,$c,$d)=arity(shift,4);my $g=str($a);my @env=map {count($_,M)} arity($b,2);my($k,$n)=(count($c,M),count($d,M));need($g=~/\A(?:shared|influence)\z/&&total(@env)>0&&$n>0&&$k<=$n);my @o=(0)x4;my @f=(0,0);
 for my $u(0,1){for my $e(0,1){my $w=$env[$u]*($e?$k:$n-$k);$o[2*$u+($u^$e)]+=$w;$f[$_]+=$w*(($g eq 'shared'?$u:$_)^$e) for 0,1}}
 [[map {I($_)} @o],[map {ratio($_,total(@o))} @f]]},
C16=>sub{my($a,$b)=arity(shift,2);my $cut=count($b,M);need($cut>=45);my @m=map {[]} 1..5;
 for(sample($a,8)){my @v=map {count($_,M)} @$_;need(45<=$v[0]&&$v[0]<=$v[1]&&$v[6]>=1&&$v[6]<=4&&$v[7]>=1&&$v[7]<=4);push @{$m[1]},$v[3] if $v[1]>=$cut;next if $v[0]<$cut;
  my $d=$v[3]-$v[2];push @{$m[0]},$v[2];push @{$m[2]},$d;push @{$m[3]},$d if $v[5]<$v[4];push @{$m[4]},$d if $v[7]>$v[6]}
 [gap($m[1],$m[0]),map {R(mean(@$_))} @m[2..4]]},
C15=>sub{my($a,$b,$c)=arity(shift,3);my($d,$wave)=(count($b,9),bit($c));my %s;for(sample($a,2)){my $g=str($_->[0]);need($g eq 'child'||$g eq 'club');$s{$g}=1 if count($_->[1],2)>=($g eq 'child'?2:1)}
 $d+=keys %s;[I($d),$d<11?I(6+2*$wave-2*$d):undef]},
C11=>sub{my($a)=arity(shift,1);my(@t,@y);my @g=([],[]);for(sample($a,3)){my @v=map {count($_,4)} grep {!isnull($_)} arity($_->[0],5);need($_>=1) for @v;my($s,$y)=(bit($_->[1]),bit($_->[2]));next if @v<3;push @t,mean(@v);push @y,$y;push @{$g[$s]},$y}
 [R(mean(@t)),R(mean(@y)),@{$g[0]}&&@{$g[1]}?R((mean(@{$g[0]})+mean(@{$g[1]}))/2):undef]},
);
Kit::serve(sub{my($id,$x)=@_;($rule{substr $id,2}//die "no rule $id\n")->($x)});
