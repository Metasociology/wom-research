# The checks of 39 studies as functions of their inputs. A request is [operation, parameters].
use strict;use warnings FATAL=>'all';no warnings 'recursion';use Kit;use Args;use POSIX qw(floor cosh sinh);
sub cnt {my($v,$lo,$hi)=@_;my $n=count($v,$hi);need($n>=$lo);$n}
sub sized {my($v,$lo,$hi)=@_;my @l=lst($v);need(@l>=$lo&&@l<=$hi);@l}
sub reals {my($v,$lo,$hi)=@_;map {number($_,$lo,$hi)} lst($v)}
sub counts {my($v,$lo,$hi)=@_;map {cnt($_,$lo,$hi)} lst($v)}
sub words {map {str($_)} lst($_[0])}
sub word {my($v,@ok)=@_;my $s=str($v);need(grep {$_ eq $s} @ok);$s}
sub Rs {[map {R($_)} @_]}
sub Is {[map {I($_)} @_]}
sub show {[map {Is(@$_)} @_]}
sub bools {[map {B($_)} @_]}
sub less {exact($_[0],1,$_[1],-1)}
sub plus {exact(map {($_,1)} @_)}
sub risk {1/(1+exp(-$_[0]))}
sub pct {$_[1]?R(100*$_[0]/$_[1]):undef}
sub ln {log $_[0]}
sub lower {my $m=shift;for(@_){$m=$_ if $_<$m}$m}
sub upper {my $m=shift;for(@_){$m=$_ if $_>$m}$m}
sub sorted {my %h=map {$_=>1} @_;sort {$a<=>$b} keys %h}
# Rows of whole numbers in order, each once.
sub tidy {my %h=map {("@$_"=>$_)} @_;sort {for my $i(0..$#$a){my $c=$a->[$i]<=>$b->[$i];return $c if $c}0} values %h}
sub permute {my($n,@x)=@_;return [] unless $n;map {my $i=$_;map {[$x[$i],@$_]} permute($n-1,@x[grep {$_!=$i} 0..$#x])} 0..$#x}
sub near {my($k,$n,$printed,$unit)=@_;floor((2*$unit*$k+$n)/(2*$n))==$printed}   # half goes up
sub matching {my($n,@r)=@_;grep {near($_,$n,@r)} 0..$n}
sub key {join "\0",@_}

sub jobs {map {maybe($_,sub{count($_[0],20)})} lst($_[0])}
sub people {my($v,$n)=@_;my @e=map {[map {count($_,20)} @$_]} rows($v,2);need($_->[0]<$n&&$_->[1]<$n&&$_->[0]!=$_->[1]) for @e;uniq(map {join ' ',lower(@$_),upper(@$_)} @e);@e}
sub across {my($e,$jobs,$areas)=@_;scalar grep {my($i,$j)=@$_;$areas->[$i]==$areas->[$j]&&$jobs->[$i]!=$jobs->[$j]} @$e}
sub rates {my($v)=@_;sized($v,1,20);map {my($y,$n)=(whole($_->[0]),cnt($_->[1],1,1000000));need($y<=$n);[$y,$n]} rows($v,2)}

my %foundations=(
'F06.profile'=>sub{
 my @p=arity(shift,6);my($cut,$slope,$at,$target,$h)=map {number($p[$_],@{([-10,10],[-3,3],[0,5],[.001,.999],[0,4])[$_]})} 0..4;my $n=cnt($p[5],1,6);
 # The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
 my $m=(1-2*$target)*cosh($h);my $root=sqrt($m*$m+4*(1-$target)*$target);my $x=ln($m>0?2*$target/($root+$m):($root-$m)/(2*(1-$target)));
 O(center=>R($x-$slope*$at-$cut),rates=>Rs(map {my $y=$x+$slope*($_-$at);50*(risk($y-$h)+risk($y+$h))} 0..$n-1),middle=>R(100*risk($x-$slope*$at)))},
'F06.steps'=>sub{my($t)=arity(shift,1);my @t=counts($t,0,1000000);need(@t>0);Rs(map {($t[$_]-$t[$_-1])/10} 1..$#t)},
'F02.recover'=>sub{
 my($n,$t)=arity(shift,2);$n=cnt($n,1,1000);sized($t,1,6);my @t=counts($t,0,1000);my @fits=map {my $s=$_;[grep {abs(2000*$_-2*$s*$n)<$n} 0..$n]} @t;my @edge=map {my $s=$_;[grep {abs(2000*$_-2*$s*$n)==$n} 0..$n]} @t;
 O(fits=>show(@fits),boundary=>show(@edge),total=>(grep {@$_!=1} @fits)?undef:I(total(map {$_->[0]} @fits)))},
'F02.splits'=>sub{
 my($f,$l)=arity(shift,2);arity($f,3);my @f=counts($f,0,40);$l=count($l,120);need($f[2]>0&&$f[0]+$f[1]>0);my @r=map {my $x=$_;map {[$x,$_,$l-$x-$_]} grep {my $c=$l-$x-$_;$c>=0&&$c<=$f[2]} 0..$f[1]} 0..$f[0];
 O(count=>I(scalar @r),total=>I(total(@f)),splits=>show(@r),gaps=>Rs(map {$_/$f[2]-($l-$_)/($f[0]+$f[1])} sorted(map {$_->[2]} @r)))},
'F08.bounds'=>sub{
 my($t,$c,$h,$s)=arity(shift,4);($c,$h,$s)=(number($c,0,1000),number($h,0,10),number($s,0,1));need($c>$h);sized($t,1,6);
 my @r=map {my($n,$y)=(cnt($_->[0],2,1000000),number($_->[1],0,100));need($y>$s);[ln(less($c,$h)/plus($y,$s))/ln($n),ln(plus($c,$h)/less($y,$s))/ln($n)]} rows($t,2);
 O(bounds=>[map {Rs(@$_)} @r],low=>R(upper(map {$_->[0]} @r)),high=>R(lower(map {$_->[1]} @r)))},
'F08.curve'=>sub{my($c,$p,$n)=arity(shift,3);($c,$p)=(number($c,.01,1000),number($p,.2,3));sized($n,1,6);O(at=>Rs(map {$c*$_**-$p} counts($n,1,1000000)),cutoff=>R($c**(1/$p)))},
'F08.deviations'=>sub{my($c,$p,$seen)=arity(shift,3);$c=number($c,.01,1000);sized($p,1,4);sized($seen,1,6);my @p=reals($p,.2,3);[map {my($n,$v)=(cnt($_->[0],1,1000000),number($_->[1],0,1000));Rs(map {abs($c*$n**-$_-$v)} @p)} rows($seen,2)]},
'F20.reports'=>sub{
 my($k,$nested)=arity(shift,2);my @k=map {maybe($_,\&flag)} arity($k,4);$nested=flag($nested);
 my @r=grep {my $r=$_;!(grep {defined $k[$_]&&!!$k[$_]!=$r->[$_]} 0..3)&&(!$nested||$r->[0]>=$r->[1]&&$r->[2]>=$r->[3])} map {my $m=$_;[map {$m>>$_&1} 3,2,1,0]} 0..15;
 my @o=map {my($p,$q,$r,$s)=@$_;[$p&$q&$r&$s,($p&$r)|($q&$s),($p|$q)&($r|$s)]} @r;
 O(rows=>[map {bools(@$_)} @r],outcomes=>[map {bools(@$_)} @o],counts=>Is(map {my $i=$_;scalar grep {$_->[$i]} @o} 0..2),differ=>[map {bools(@{$r[$_]})} grep {$o[$_][1]!=$o[$_][2]} 0..$#r],distinct=>[map {bools(@$_)} tidy(@o)])},
'F20.openings'=>sub{my($x)=arity(shift,1);my %h=map {$_=>1} words($x);I(scalar keys %h)},
'F17.contacts'=>sub{my($e,$j,$r)=arity(shift,3);my @j=jobs($j);my @r=jobs($r);need(@j==@r&&!grep {!defined} @j,@r);I(across([people($e,scalar @j)],\@j,\@r))},
'F17.assignments'=>sub{
 my($k,$e,$j,$r)=arity(shift,4);$k=cnt($k,1,5);sized($j,0,12);my @j=jobs($j);my @r=jobs($r);need(@j==@r&&!grep {!defined} @r);my @e=people($e,scalar @j);my @blank=grep {!defined $j[$_]} reverse 0..$#j;need(@blank<=4);
 my @c=map {my $m=$_;for my $i(@blank){$j[$i]=$m%$k;$m=int($m/$k)}across(\@e,\@j,\@r)} 0..$k**@blank-1;O(counts=>Is(@c),distinct=>Is(sorted(@c)))},
'F10.rates'=>sub{
 my($r,$w)=arity(shift,2);my @r=rates($r);my @w=rates($w);need(@r==@w);my $n=total(map {$_->[1]} @w);my $s=summed(map {$r[$_][0]*$w[$_][1]/$r[$_][1]} 0..$#r)/$n;
 O(overall=>R(total(map {$_->[0]} @r)/total(map {$_->[1]} @r)),standardized=>R($s),change=>R($s-total(map {$_->[0]} @w)/$n),each=>Rs(map {$_->[0]/$_->[1]} @r))},
'F11.joint'=>sub{
 my($r)=arity(shift,1);my %level=(no=>0,'yes*'=>1,yes=>2);my @low=map {lower(map {isnull($_)?-1:$level{word($_,keys %level)}} @$_)} rows($r,2);my($both,$wide,$strict)=map {my $k=$_;scalar grep {$_>=$k} @low} 0..2;O(both=>I($both),strict=>I($strict),inclusive=>I($wide))},
'F11.block'=>sub{
 my($n,$l,$r,$k)=arity(shift,4);($n,$k)=(count($n,30),count($k,8));my @l=map {count($_,8)} arity($l,3);my @r=map {count($_,8)} arity($r,3);need($k<=total(@l)&&$k<=total(@r)&&total(@l,@r)-$k<=$n);my @o;
 # The four cells without a "no". The other reported pairs need a "no" on at least one side.
 for my $c(0..lower($l[0],$r[0])){for my $d(0..lower($l[0]-$c,$r[1])){for my $e(0..lower($l[1],$r[0]-$c)){for my $f(0..lower($l[1]-$e,$r[1]-$d)){
  my $q=$c+$d+$e+$f;my $right=lower($l[0]+$l[1]-$q,$r[2]);my $below=lower($r[0]+$r[1]-$q,$l[2]);push @o,[$c,$q] if $q<=$k&&$k<=$q+$right+$below+lower($r[2]-$right,$l[2]-$below)}}}}
 show(tidy(@o))},
'F11.totals'=>sub{
 my($p)=arity(shift,1);my @t=([0,0]);for my $x(sized($p,0,6)){sized($x,1,12);my @x=map {[map {count($_,20)} @$_]} rows($x,2);@t=tidy(map {my $s=$_;map {[$s->[0]+$_->[0],$s->[1]+$_->[1]]} @x} @t)}
 O(totals=>show(@t),strict=>Is(sorted(map {$_->[0]} @t)),inclusive=>Is(sorted(map {$_->[1]} @t)))},
);

# One for the person and alpha for each step further down. A circle has no end.
sub walk {my($p,$e,$alpha,$known,$above)=@_;need(!$above->{$p});return $known->{$p} if exists $known->{$p};my %on=(%$above,$p=>1);$known->{$p}=1+$alpha*summed(map {walk($_->[1],$e,$alpha,$known,\%on)} grep {$_->[0] eq $p} @$e)}
my %applications=(
'F15.open'=>sub{my($x,$d)=arity(shift,2);my %h=map {$_=>1} words($x);my @x=keys %h;my %t=map {my @s=map {str($_)} @$_;(key(@s)=>1,key(reverse @s)=>1)} rows($d,2);I(scalar map {my $i=$_;grep {!$t{key($x[$i],$x[$_])}} 0..$i-1} 0..$#x)},
'F15.followups'=>sub{
 my($q,$s,$d)=arity(shift,3);sized($q,0,5);sized($s,0,5);my @q=map {[str($_->[0]),whole($_->[1])]} keyed($q,2);my @s=map {[whole($_->[0]),str($_->[1])]} rows($s,2);my @d=map {[whole($_->[0]),str($_->[1]),str($_->[2])]} rows($d,3);uniq(map {$_->[1]} @s);need(@s<=@q);
 my @o;for my $m(permute(scalar @s,@q)){next if grep {$m->[$_][1]>=$s[$_][0]} 0..$#s;push @o,scalar grep {my($c,$r)=($m->[$_],$s[$_]);grep {$_->[0]>$r->[0]&&$_->[1] eq $r->[1]&&$_->[2] eq $c->[0]} @d} 0..$#s}
 Is(sort {$a<=>$b} @o)},
'C01.ratio'=>sub{my($c,$s,$h)=map {number($_,0,1e6)} arity(shift,3);need(lower($c,$s)>$h);O(ratio=>R($c/$s),range=>Rs(less($c,$h)/plus($s,$h),plus($c,$h)/less($s,$h)))},
'C02.scores'=>sub{
 my($c,$alpha,$repeat,$ask)=arity(shift,4);sized($c,1,20);sized($ask,1,8);my @e=map {[map {str($_)} @$_]} rows($c,2);$alpha=share($alpha);my %seen;@e=grep {!$seen{key(@$_)}++} @e unless flag($repeat);
 my %known;walk($_->[0],\@e,$alpha,\%known,{}) for @e;Rs(map {need(exists $known{$_});$known{$_}} words($ask))},
'C02.odds'=>sub{my($x,$p)=arity(shift,2);sized($x,0,10);my @x=reals($x,-20,20);$p=share($p);need($p>0&&$p<1);my $s=@x?plus(@x):0;O(log_odds_change=>R($s),odds_ratio=>R(exp $s),new_pct=>R(100*risk(ln($p/(1-$p))+$s)))},
'C04.retention'=>sub{my($k,$n,$c)=arity(shift,3);($k,$n,$c)=(whole($k),cnt($n,1,1000000),number($c,-20,20));need($k<=$n);O(calculated_pct=>pct($k,$n),hazard_ratio=>R(exp $c))},
'C04.histories'=>sub{
 my($people,$seen)=arity(shift,2);$people=count($people,40);sized($seen,1,7);my @n=counts($seen,0,40);my @now=([$people,0]);my @end;
 for my $w(0..$#n){my(@next,$n);$n=$n[$w];
  for(@now){my($never,$once)=@$_;my $often=$people-$never-$once;for my $fresh(0..lower($never,$n)){for my $second(0..lower($once,$n-$fresh)){next if $n-$fresh-$second>$often;push @next,[$never-$fresh,$once+$fresh-$second];push @end,[$often+$second,$fresh] if $w==$#n&&$fresh==$never}}}
  @now=tidy(@next)}
 show(tidy(@end))},
'C05.top'=>sub{
 my($who,$ties,$other,$k,$dense)=arity(shift,5);sized($who,1,12);my @who=names($who);my @other=names($other);my %in=map {$_=>1} @other;need(@who==@other&&!grep {!$in{$_}} @who);my $g=graph(\@who,[rows($ties,2)],1);($k,$dense)=(count($k,12),flag($dense));
 my @n=map {my $j=$_;scalar grep {$_->{$j}} @$g} 0..$#who;my @top=grep {my $v=$n[$_];my @h=grep {$_>$v} @n;@h=sorted(@h) if $dense;$v>0&&@h<$k} 0..$#n;my @x=by_text(@who[@top]);my @y=by_text(@other[@top]);my %y=map {$_=>1} @y;
 O(incoming=>Is(sort {$b<=>$a} grep {$_>0} @n),first=>[map {S($_)} @x],second=>[map {S($_)} @y],both=>[map {S($_)} grep {$y{$_}} @x])},
'C05.between'=>sub{
 my($who,$ties)=arity(shift,2);sized($who,0,7);my @who=names($who);my $g=graph(\@who,[rows($ties,2)],1);my @d=map {steps($g,$_)} 0..$#who;my @ways;
 for my $s(0..$#who){$ways[$s]={$s=>1};for my $v(sort {$d[$s]{$a}<=>$d[$s]{$b}} keys %{$d[$s]}){next if $v==$s;$ways[$s]{$v}=total(map {$ways[$s]{$_}} grep {$d[$s]{$_}==$d[$s]{$v}-1&&$g->[$_]{$v}} keys %{$d[$s]})}}
 Rs(map {my $v=$_;summed(map {my $s=$_;map {$ways[$s]{$v}*$ways[$v]{$_}/$ways[$s]{$_}} grep {$_!=$s&&$_!=$v&&exists $d[$v]{$_}&&$d[$s]{$v}+$d[$v]{$_}==$d[$s]{$_}} sort keys %{$d[$s]}} grep {$_!=$v&&exists $d[$_]{$v}} 0..$#who)} 0..$#who)},
'C06.inflow'=>sub{my($x,$h,$c)=arity(shift,3);my @x=map {whole($_)} lst($x);($h,$c)=(whole($h),cnt($c,1,1000000));need(!grep {$_<$c} @x);my $s=total(@x);O(origins_at_threshold=>I(scalar @x),origins_with_arrivals=>Is(scalar @x,@x+($c>1?$h:0)),students=>Is($s,$s+$h*($c-1)))},
'C06.minimum'=>sub{my($n,$s)=arity(shift,2);$n=cnt($n,1,20000);sized($s,1,5);Is(map {int($n*($_-1)/(100*$_))+1} counts($s,1,1000))},
'C06.scores'=>sub{
 my($f,$cut,$beta,$ask,$into)=arity(shift,5);my @f=map {[str($_->[0]),str($_->[1]),whole($_->[2])]} rows($f,3);($cut,$beta,$into)=(whole($cut),number($beta,-1,1),flag($into));sized($ask,0,8);need(!grep {$_->[0] eq $_->[1]} @f);uniq(map {key(@$_[0,1])} @f);
 my %near;for(@f){my($p,$q,$n)=@$_;($p,$q)=($q,$p) if $into;push @{$near{$p}},$q if $n>=$cut}Rs(map {my @l=@{$near{$_}//[]};@l+$beta*total(map {scalar @{$near{$_}//[]}} @l)} words($ask))},
'C06.qualify'=>sub{my($x,$c)=arity(shift,2);$c=whole($c);I(scalar grep {$_>=$c} map {whole($_)} lst($x))},
'C07.net'=>sub{my($p,$q)=map {count($_)} arity(shift,2);I($p-$q)},
);

my %health=(
'C09.gaps'=>sub{my($x,$h)=arity(shift,2);sized($x,1,20);my @x=map {[map {number($_)} @$_]} rows($x,2);$h=number($h,0,100);O(differences=>Rs(map {less(@$_)} @x),minimum_first=>R(exact($x[0][0],1,$x[0][1],-1,$h,-2)))},
'C09.partial'=>sub{my($c,$s,$n)=arity(shift,3);my $t=number($c,-1e6,1e6)/number($s,1e-3,1e6);R($t/sqrt($t*$t+cnt($n,3,1000000)-2))},
'C23.sizes'=>sub{my($f,$l)=arity(shift,2);my($p,$q)=map {cnt($_,1,1000000)} arity($f,2);$l=whole($l);O(printed_gap=>I(abs($p-$q)),size_ratios=>Rs($l/$p,$l/$q),possible_overlap=>Is(0,lower($l,$p,$q)))},
'C23.rate'=>sub{my($p,$n)=map {whole($_)} arity(shift,2);need($p<=$n);ratio($p,$n)},
'C10.contrast'=>sub{
 my($p,$s,$q,$t,$z,$r)=arity(shift,6);my $d=less(number($p),number($q));($s,$t,$z)=(number($s,.001,100),number($t,.001,100),number($z,.01,100));sized($r,0,10);my $far=less($s,$t);
 O(difference=>R($d),absolute_z=>[map {ratio(abs $d,sqrt($far*$far+2*less(1,$_)*$s*$t))} reals($r,-1,1)],critical_rho=>R(($s*$s+$t*$t-($d/$z)**2)/(2*$s*$t)))},
'C12.reverse'=>sub{my($x)=arity(shift,1);sized($x,1,20);my @x=reals($x,-1e6,100);need(!grep {$_>=100} @x);O(remaining=>Rs(map {less(100,$_)} @x),reversed=>Rs(map {100*$_/less(100,$_)} @x))},
'C16.bounds'=>sub{my($t,$r,$p,$q)=arity(shift,4);sized($t,1,10);my @t=reals($t);($r,$p,$q)=(number($r),number($p,0,1e6),number($q,0,1e6));my($c,$lo)=(plus(@t),abs less($p,$q));O(change=>R($c),reference_contrast=>R(plus(@t,$r)),se=>Rs($lo,plus($p,$q)),cap=>ratio(abs $c,$lo))},
'C16.overlap'=>sub{my($n,$s,$q)=arity(shift,3);($n,$q)=(whole($n),whole($q));my $p=count($s,3000000)-2*$n;need($p>=0&&$p<=$n&&$q<=$n);show(map {[$_,$p-$_,$q-$_]} lower($p,$q),upper(0,$p+$q-$n))},
'C15.roles'=>sub{my($x)=arity(shift,1);my %r;for(rows($x,2)){my($k,$d)=(word($_->[0],'child','association'),word($_->[1],'monthly','fortnightly'));$r{$k}=1 if $k eq 'association'||$d eq 'fortnightly'}I(scalar keys %r)},
'C15.curves'=>sub{
 my($p,$step,$last,$at,$times)=arity(shift,5);($p,$step,$last,$at)=(count($p,100),count($step,10),cnt($last,1,30),count($at,30));need($at<$last);sized($times,0,8);
 [map {my $t=$_;my @y=map {$p*$_-$_*$_+$step*$t*$_} 0..$last;my $top=upper(@y);[Is(grep {$y[$_]==$top} 0..$last),I($y[$at+1]-$y[$at])]} counts($times,0,50)]},
'C11.means'=>sub{my($x,$least)=arity(shift,2);$least=count($least,30);my @x=map {sized($_,upper(1,$least),30);[counts($_,0,100)]} sized($x,1,20);Rs(mean(map {total(@$_)/@$_} @x),mean(map {@$_} @x))},
'C11.values'=>sub{my($c,$s)=arity(shift,2);sized($c,0,10);$s=number($s,-20,20);Rs(map {exp less($s,$_)} reals($c,-20,20))},
'C11.interval'=>sub{my($v,$h,$c,$k)=arity(shift,4);($v,$h,$c,$k)=(number($v,0,1000),number($h,0,100),number($c,-20,20),number($k,0,10));need($v>$h);Rs(ln(less($v,$h))-$c-$k,ln(plus($v,$h))-$c+$k)},
);

sub allowed {my($i,$j,$g,$within)=@_;$i!=$j&&(int($i/$g)==int($j/$g))==$within}
# Rows to fill, columns taken, changes so far. Adds to the histogram.
sub lost {my($i,$taken,$gone,$g,$within,$old,$n)=@_;if($i==2*$g){$n->[$gone]++;return}for my $j(0..2*$g-1){lost($i+1,$taken|1<<$j,$gone+($old->[$i]!=$j),$g,$within,$old,$n) if !($taken>>$j&1)&&allowed($i,$j,$g,$within)}}
# Four cells times 2(2q-1), so that nothing is divided before the signs are known.
sub cells {
 my($q,$c,$s)=@_;my @both=($s,$q,$s,$q,$q,$q,$q,$q,$s,-1,$c,1,$q,-2);my @off=map {$_%2?$both[$_]:-$both[$_]} 0..$#both;my $twice=2*exact($q,2,1,-1);
 my @o=map {100000*($_/$twice)} exact(@both),exact(($q,$q)x4,$q,-2,@off),exact($c,2,$q,2,1,-2,@off),exact(($s,$q)x4,$s,-2,@off);need(!grep {$_<0} @o);@o}
my %relations=(
'F12.gaps'=>sub{
 my($x,$mixed)=arity(shift,2);$mixed=flag($mixed);my %n=map {$_=>[]} qw(base low high all);for(rows($x,3)){my($y,$f,$h)=(count($_->[0],1000),flag($_->[1]),maybe($_->[2],sub{word($_[0],'low','high')}));if(!defined $h){push @{$n{base}},$y if $f}elsif($mixed||!$f){push @{$n{$_}},$y for $h,'all'}}
 my %m=map {$_=>mean(@{$n{$_}})} keys %n;O(route=>R(minus(@m{qw(all base)})),helper=>R(minus(@m{qw(high low)})))},
'R05.tables'=>sub{
 my($n,@r)=arity(shift,6);$n=cnt($n,2,400);my $ask=count(pop @r,400);@r=map {count($_,100)} @r;my @o;for my $s(1..$n-1){my @q=matching($n-$s,$r[3],100);for my $p(matching($s,$r[2],100)){push @o,map {[$s,$p,$_]} grep {$p+$_>0&&near($p+$_,$n,$r[0],100)&&near($p,$p+$_,$r[1],100)} @q}}
 O(candidates=>show(@o),count=>I(scalar @o),low=>I(@o?$o[0][0]:undef),high=>I(@o?$o[-1][0]:undef),asked=>I(scalar grep {$_->[0]==$ask} @o))},
'R05.sum'=>sub{my($x)=arity(shift,1);I(total(map {whole($_)} lst($x)))},
'R07.status'=>sub{my($talk,$through,$first,$last)=map {whole($_)} arity(shift,4);need($talk<$first&&$first<=$last);S($last<=$through?'conflict':$first>$through?'compatible':'unknown')},
'R07.flows'=>sub{my($e,$k,$p,$q)=arity(shift,4);my %k=map {$_=>1} words($k);($p,$q)=(str($p),str($q));my @e=map {[map {str($_)} @$_]} rows($e,4);I(scalar grep {$_->[0] eq 'transfer'&&$k{$_->[1]}&&$_->[2] eq $p&&$_->[3] eq $q} @e)},
'R08.losses'=>sub{
 my($g,@old)=arity(shift,3);$g=cnt($g,2,4);my @n;for my $k(0,1){my @x=counts($old[$k],0,7);need(@x==2*$g);uniq(@x);need($x[$_]<2*$g&&allowed($_,$x[$_],$g,$k==0)) for 0..$#x;my @h=(0)x(2*$g+1);lost(0,0,0,$g,$k==0,\@x,\@h);push @n,\@h}
 O(map {my $i=$_;map {("$i,$_"=>I($n[0][$i]*$n[1][$_]))} grep {$n[0][$i]*$n[1][$_]} 0..2*$g} 0..2*$g)},
'R08.counts'=>sub{my($n,@r)=arity(shift,4);$n=cnt($n,1,3000);my @m=map {[matching($n,count($_,1000),1000)]} @r;my %c=map {$_=>1} @{$m[2]};show(map {my $p=$_;map {[$p,$_,$n-$p-$_]} grep {$c{$n-$p-$_}} @{$m[1]}} @{$m[0]})},
'R13.adjusted'=>sub{my($o,$c)=map {share($_)} arity(shift,2);need($c<1);my $x=100*less($o,$c)/less(1,$c);
 # Six places, and a value in the middle goes up. x*1e6 may miss the middle by a few steps in floats, so the step is settled on the numbers as written.
 my $reached=sub{exact(2e8,$o,-2e8,$c,1,1,-1,$c,-2*$_[0],1,2*$_[0],$c)>=0};my $k=floor($x*1e6+.5);
 if(abs($k)<2**53){$k-- until $reached->($k);$k++ while $reached->($k+1)}      # beyond this a float holds no six places
 O(pct=>R($x),rounded=>R($k/1e6))},
'R13.mass'=>sub{
 my($q,$c,$o,$k)=arity(shift,4);($q,$c,$o,$k)=(share($q),share($c),share($o),number($k,-1,1));need($q!=.5);my @x=cells($q,$c,$o);my @y=cells($q,$c,exact($c,1,$k,1,$k,-$c));
 O(p2=>R(exact($c,1,$q,1,1,-1)/exact($q,2,1,-1)),tables=>[Rs(@x),Rs(@y)],shifted=>R(summed(map {abs($x[$_]-$y[$_])} 0..3)/2))},
'R13.marks'=>sub{my($x)=arity(shift,1);my @r=map {total(map {bit($_)} lst($_))} lst($x);O(rows=>Is(@r),total=>I(total(@r)))},
'R13.change'=>sub{my($c)=arity(shift,1);$c=number($c,-20,20);R(200*exp($c/2)*sinh($c/2))},       # exp(c)-1 without a difference
'R22.compare'=>sub{
 my($t,$s)=map {[map {[map {word($_,'+','-','ns','?')} @$_]} rows($_,2)]} arity(shift,2);need(@$t==@$s);my %turn=('+'=>'-','-'=>'+');my @o;
 for my $swap(0,1){for my $turn(0,1){my @n=(0,0,0);for my $i(0..$#$t){for my $j(0,1){my($x,$y)=($t->[$i][$j^$swap],$s->[$i][$j]);next if $y eq '?';$x=$turn{$x}//$x if $turn;$n[$x eq '?'?2:$x eq $y?0:1]++}}push @o,\@n}}
 show(@o)},
'R03.weights'=>sub{
 my($l,$known,$miss,$other)=arity(shift,4);sized($l,1,6);sized($other,1,10);my @l=reals($l,0,1);my @known=reals($known,0,1);my @o=reals($other,0,1);$miss=count($miss,3);my $n=@known+$miss;need($n>0);my @x=([@known]);@x=map {my $k=$_;map {[@$k,$_]} @l} @x for 1..$miss;
 my @c=(0,0,0);$c[1+(exact((map {($_,scalar @o)} @$_),map {($_,-$n)} @o)<=>0)]++ for @x;my @m=map {plus(@$_)/$n} @x;O(range=>Rs(lower(@m),upper(@m)),counts=>Is(@c),other=>R(plus(@o)/@o))},
'R03.variance'=>sub{my($x)=arity(shift,1);my @x=map {count($_,1000)} sized($x,2,50);my($n,$s)=(scalar @x,total(@x));my $ss=$n*total(map {$_*$_} @x)-$s*$s;my @v=($ss/($n*$n),$ss/($n*($n-1)));O(variances=>Rs(@v),sd=>Rs(map {floor(sqrt($_)*1000+.5)/1000} @v))},
);

my %bridges=(
'R23.compare'=>sub{
 my($r,$c)=arity(shift,2);my @r=map {maybe($_,sub{my($p,$q)=map {word($_,'higher','lower')} arity($_[0],2);$p eq $q?'higher':'lower'})} lst($r);my @c=map {word($_,'higher','lower','unclear')} lst($c);need(@r==@c);[map {defined $r[$_]?B($r[$_] eq $c[$_]):undef} 0..$#r]},
'R23.tally'=>sub{
 my($w,$who)=arity(shift,2);$who=str($who);my(@got,@sent);for my $x(lst($w)){my @e=map {[map {str($_)} @$_]} rows($x,2);uniq(map {key(@$_)} @e);for(@e){my($p,$q)=@$_;need($p ne $q);push @got,$p if $q eq $who;push @sent,$q if $p eq $who}}
 my %g=map {$_=>1} @got;my %s=map {$_=>1} @sent;Is(scalar @got,scalar @sent,scalar keys %g,scalar keys %s)},
'R24.friend'=>sub{my($x)=arity(shift,1);isnull($x)?undef:B(cnt($x,1,6)>3)},
'R24.contrast'=>sub{my($e,$x,$p,$q)=arity(shift,4);my $d=less(number($e),number($x));($p,$q)=(number($p,0,1e6),number($q,0,1e6));my($lo,$hi)=(abs less($p,$q),plus($p,$q));O(egoMinusAlter=>R($d),se=>Rs($lo,$hi),absRatio=>[ratio(abs $d,$hi),ratio(abs $d,$lo)])},
'R25.turnover'=>sub{
 my($n,@r)=arity(shift,4);$n=cnt($n,1,1000000);my($seen,$same,$other)=map {whole($_)} @r;need($other<=$same&&$same<=$seen&&$seen<=$n);my $c=$seen-$same+$other;
 O(sameNames=>I($same-$other),differentSize=>I($seen-$same),changed=>I($c),sameSizePct=>pct($other,$same),completePct=>pct($c,$seen),missing=>I($n-$seen),allPctIfMissingBinary=>[pct($c,$n),pct($c+$n-$seen,$n)])},
'R25.lists'=>sub{my($k,$m)=map {count($_,12)} arity(shift,2);need($k<=$m);my $ch=sub{my($n,$r)=@_;return 0 if $r<0||$r>$n;my $c=1;$c=$c*($n-$_)/($_+1) for 0..$r-1;$c};Is(map {$ch->($k,$_)*$ch->($m-$k,$k-$_)} 0..$k)},
'R26.capped'=>sub{my($c,$w)=arity(shift,2);my @c=map {whole($_)} sized($c,2,20);$w=number($w,0,100);my $n=total(@c);my $x=$n?100*$c[-1]/$n:undef;O(people=>I($n),nominations=>I(total(map {$_*$c[$_]} 0..$#c)),unweightedPct=>R($x),weightedMinusUnweightedPp=>R(minus($w,$x)))},
'R26.changes'=>sub{
 my($all,@p)=arity(shift,5);sized($all,0,7);my @who=names($all);my @sets;for my $k(0,1){my $shown=0;$shown|=1<<at_name(\@who,{t=>'s',v=>$_}) for names($p[$k]);my $f=maybe($p[$k+2],\&flag);push @sets,[grep {($_&$shown)==$shown&&(!defined $f||!!$f==($_!=$shown))} 0..(1<<@who)-1]}
 Is(sorted(map {my $x=$_;map {sprintf('%b',$x^$_)=~tr/1//} @{$sets[1]}} @{$sets[0]}))},
);

my %comparisons=(
'F04.unions'=>sub{my($p,$q)=map {count($_,1000)} arity(shift,2);Is(upper($p,$q)..$p+$q)},
'R28.paths'=>sub{my($n)=arity(shift,1);$n=cnt($n,1,4);[map {my @o=@$_;[map {my @now=(0)x$n;$now[$_]=1 for @o[0..$_-1];Is(@now)} 0..$n]} permute($n,0..$n-1)]},
'R29.concentration'=>sub{
 my($x)=arity(shift,1);sized($x,2,30);my @x=reals($x,0,1e9);return undef unless grep {$_>0} @x;my @s=map {my $i=$_;mean(map {my $t=upper($x[$i],$x[$_]);$x[$i]/$t/($x[$i]/$t+$x[$_]/$t)} grep {$_!=$i&&upper($x[$i],$x[$_])>0} 0..$#x)-.5} 0..$#x;R(mean(map {$_*$_} @s))},
'R30.losses'=>sub{my($x)=arity(shift,1);sized($x,0,50);my @x=reals($x);Rs(plus(map {abs} @x),exact(map {($_,$_)} @x))},
);

my %corrections=(
'R31_X03.increment'=>sub{my($p,$q,$f)=arity(shift,3);($p,$q)=(share($p),share($q));my @f=map {flag($_)} arity($f,4);need(!(grep {!$_} @f)&&$p<=$q);R(less($q,$p))},
'R15.times'=>sub{my($x)=arity(shift,1);Rs(map {sized($_,1,10);exp plus(reals($_,-20,20))} sized($x,0,10))},
'R15.months'=>sub{my($c,$s,$age,$w)=arity(shift,4);($c,$s,$age)=(number($c,-20,20),number($s,-1,1),number($age,0,80));sized($w,1,6);my @t=map {number($_->[0],-.05,.05)*$age*$age/cnt($_->[1],1,1000000)} rows($w,2);my $m=exact($c,1,$s,$age);O(ageTerm=>Rs(@t),months=>Rs(map {exp($m+$_)} @t))},
'R32.risk'=>sub{my($r,$p)=arity(shift,2);($r,$p)=(number($r,0,100),share($p));need($r>0&&$p>0&&exact($r,$p,1,-1)<=0);Rs(100*exact($r,$p),100*exact($r,$p,1,-$p))},
'R32.range'=>sub{my($x)=arity(shift,1);sized($x,1,20);[map {my($f,$lo,$hi)=map {number($_)} @$_;need($lo<=$hi);Rs(less($lo,$f),less($hi,$f))} rows($x,3)]},
);

my %group=(foundations=>\%foundations,applications=>\%applications,health=>\%health,relations=>\%relations,bridges=>\%bridges,comparisons=>\%comparisons,corrections=>\%corrections);
run(map {my $ops=$group{$_};("extra.$_"=>sub{my($k,$p)=arity(shift,2);my $f=$ops->{str($k)};need($f);$f->($p)})} keys %group);
