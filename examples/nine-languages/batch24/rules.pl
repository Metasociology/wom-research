# Checks behind eight comparisons of health studies. A request is [operation, parameters].
use strict;use warnings FATAL=>'all';no warnings 'recursion';use Kit;use Args;use POSIX qw(floor);
sub is_whole {my($v,$lo,$hi)=@_;isnum($v)&&$v->{v}>=$lo&&$v->{v}<=$hi&&$v->{v}==int($v->{v})}
sub whole_in {need(is_whole(@_));$_[0]{v}+0}
sub wholes {my($v,$n,$lo,$hi)=@_;map {whole_in($_,$lo,$hi)} arity($v,$n)}
sub code {my($v,$lo,$hi)=@_;isnull($v)?undef:whole_in($v,$lo,$hi)}
sub codes {my($v,$n,$hi)=@_;map {code($_,1,$hi)} arity($v,$n)}
sub flip {my($x,$top)=@_;I(defined $x?$top+1-$x:undef)}
sub yes {defined $_[0]?B($_[1]->($_[0])):undef}
sub Is {[map {I($_)} @_]}
sub words {[map {S($_)} @_]}
sub percent {my($part,$all)=@_;floor((2000*$part+$all)/(2*$all))}      # tenths of a percent, half goes up
sub hundredths {my $x=number($_[0],0,100);my $n=sprintf '%.0f',$x*100;need($n/100==$x);$n}

my %one=(path=>sub{
 my($t,$a,$b)=arity($_[0],3);my $overall=hundredths(get($t,'overall'));my $all=share(get($t,'global_p'));
 my @rate=map {hundredths($_)} arity(get($t,'nonreturn_pct'),6);my @test=map {maybe($_,\&share)} arity(get($t,'p_vs_1'),6);my %watch=map {whole_in($_,1,6)=>1} lst(get($t,'watch'));
 my $m=obj(get($t,'scheffe_upper'));my %bound;for my $k(keys %$m){need($k=~/\A([1-6])-([1-6])\z/&&$1!=$2);my $w=join '',sort($1,$2);need(!exists $bound{$w});$bound{$w}=share($m->{$k})}
 return undef unless is_whole($a,1,6)&&is_whole($b,1,6)&&$a->{v}!=$b->{v};
 my($i,$j)=map {int $_->{v}} $a,$b;my($lo,$hi)=sort($i,$j);
 O(watch=>B($watch{$i}),delta_pp=>R(($rate[$i-1]-$rate[$j-1])/100),vs_overall_pp=>R(($rate[$i-1]-$overall)/100),global_p=>R($all),vs_1_p=>R($lo==1?$test[$hi-1]:undef),scheffe_p_below=>R($bound{"$lo$hi"}))
});

my %two=(child=>sub{
 my($t,$partner)=arity($_[0],2);my @names=names(get($t,'columns'));
 my %row;for my $k(qw(partner_child single_child)){$row{$k}=[map {my($x,$m)=arity($_,2);$x=number($x,-1e6,1e6);$m=text($m);need($m=~/\A(?:\x{2021}|\*{0,3})\z/&&($x!=0||$m!~/\*/));[$x,$m]} arity(get($t,$k),scalar @names)]}
 return undef unless isbool($partner);
 my(@gains,@losses,@marginal);my @r=@{$row{flag($partner)?'partner_child':'single_child'}};
 for my $i(0..$#names){my($x,$m)=@{$r[$i]};my $n=$names[$i];if($m eq "\x{2021}"){push @marginal,$n}elsif($m){my $good=$n=~/\A(?:demand|disorder)\z/?$x<0:$x>0;if($good){push @gains,$n}else{push @losses,$n}}}
 O(reference=>S(flag($partner)?'partner_only':'alone'),gains=>words(@gains),losses=>words(@losses),marginal=>words(@marginal),hypothesis=>undef)
});

my %three=(theory=>sub{
 my($r,$m,$both)=arity($_[0],3);return undef unless isnum($r)&&real($r)>0&&isstr($m)&&text($m)=~/\A(?:\x{2020}|\*{0,3})\z/&&isbool($both);
 return S('insufficient_at_05') unless text($m)=~/\*/;my $x=real($r);return undef if $x==1;
 S(flag($both)?$x<1?'ratio_decreases':'ratio_increases':$x>1?'strain_direction':'support_or_control_direction')
});

my @cell=qw(source_id page table model term contrast_group);my @said=qw(source_id page from_model to_model term contrast_group printed_p prose);
my %pairs=map {$_=>1} '1 2 main','2 3 main','2 3 interaction','5 6 men','7 8 women';my %periods=map {$_=>1} qw(pre_gt7 pre_3_7 pre_1_3 pre_le1 post_le1 post_1_3 post_3_7 post_gt7);
sub only {my($rows,$keys,@want)=@_;my @f=grep {my $r=$_;!grep {text(get($r,$keys->[$_])) ne $want[$_]} 0..$#want} lst($rows);@f==1?$f[0]:undef}
sub milli {my $v=shift;return undef unless isstr($v)&&text($v)=~/\A(-?)([0-9])[.]([0-9]{3})\z/;($1?-1:1)*"$2$3"}
sub cell {my($data,$m,$term,$period)=@_;my @at=('H20',$m<5?('1027','2'):('1030','3'),$m);
 my $r=only(get($data,'values'),\@cell,@at,$term,$period);my $e=only(get($data,'rmse'),\@cell,@at);return undef unless $r&&$e;
 my @x=map {milli($_)} get($r,'estimate'),get($r,'se'),get($e,'rmse');(grep {!defined} @x)||$x[1]<=0||$x[2]<=0?undef:\@x}
# Squared points as [numerator, denominator]. Every printed number may be off by half of its last digit. Whole numbers beyond 2^53 are refused before they are shown.
sub edge {my($full,$less,$n,$d,$s)=@_;my $m=2*$d+$s;my($x,$y)=((2*$full+$s)*$m,(2*$less-$s)*(2*$n-$s));my $top=($x-$y)*($x+$y);need(abs($top)<=9007199254740991);($top,(2000*$m)*(2000*$m))}
sub edges {my @z=@_;O(map {($_->[0]=>Is(edge(@z,$_->[1])))} ['lower',-1],['printed',0],['upper',1])}
my %four=(nested=>sub{
 my($data,@p)=arity($_[0],5);
 for(['values',[@cell],['estimate','se']],['rmse',[@cell[0..3]],['rmse']],['reports',[@said],[]]){my($part,$keys,$free)=@$_;for my $r(lst(get($data,$part))){text(get($r,$_)) for @$keys;get($r,$_) for @$free}}
 return undef unless is_whole($p[0],1,8)&&is_whole($p[1],1,8)&&isstr($p[2])&&isstr($p[3]);
 my($i,$j)=map {int $_->{v}} @p[0,1];my($term,$period)=map {text($_)} @p[2,3];return undef unless $pairs{"$i $j $term"}&&$periods{$period};
 my $page=$i<5?'1028':'1029';my $r=only(get($data,'reports'),\@said,'H20',$page,$i,$j,$term,$period);my($author,$sums,$test);
 if($r){my $q=text(get($r,'printed_p'));$author=O(page=>S($page),prose=>S(text(get($r,'prose'))),p=>S($q eq ''?undef:$q))}
 my($x,$y)=map {cell($data,$_,$term,$period)} $i,$j;
 if($x&&$y){my($f,$g)=$i==2?($x,$y):($y,$x);my $change=$y->[0]-$x->[0];
  $sums=O(full_model=>I($i==2?$i:$j),change=>R($change/1000),direct=>edges($f->[1],$g->[1],$f->[2],$g->[2]),reciprocal=>edges($f->[1],$g->[1],$g->[2],$f->[2]));
  my($n,$d)=edge($f->[1],$g->[1],$f->[2],$g->[2],0);$test=O(approx_abs_ratio=>R(sprintf('%.0f',abs($change)*1000*sqrt($d/$n))/1e6)) if $n>0}
 O(author_report=>$author,arithmetic=>$sums,difference_test=>$test)
});

my %scale=(
 rounding=>sub{my @v=arity($_[0],3);return undef if grep {!is_whole($_,0,1e6)} @v;my($n,$d,$p)=map {2*$_->{v}} @v;return undef unless $d;B(($n-1)*20000<=($p+1)*($d+1)&&($n+1)*20000>=($p-1)*($d-1))},
 orientation=>sub{my($x,$poorer)=arity($_[0],2);return undef unless isbool($poorer)&&flag($poorer)&&islist($x)&&len($x)==3&&!grep {!isnum($_)} lst($x);my @x=map {real($_)} lst($x);
  words(map {$x[$_]==0?'same':($x[$_]>0)==($_==0)?'favourable':'unfavourable'} 0..2)},
 risk=>sub{my($x,$n)=arity($_[0],2);return undef unless is_whole($n,1,9007199254740991)&&islist($x)&&len($x)==2&&!grep {!islist($_)||len($_)!=3} lst($x);
  my @v=map {lst($_)} lst($x);return undef if grep {!is_whole($_,0,$n->{v})} @v;@v=map {$_->{v}+0} @v;total(@v)==$n->{v}?Is($v[2]+$v[5],$v[5],$v[2]):undef}
);

sub ranking {my($v,$top)=@_;my @x=wholes($v,len($v),1,$top);need(scalar @x);uniq(@x);@x}
my %survey=(
 rates=>sub{my($i,$t,$m,@more)=wholes($_[0],6,0,10000000);my $extra=total(@more);my $n=$m+$extra;need($n>0&&$n<=$t&&$t<=$i);Is($extra,$n,percent($n,$i),percent($n,$t))},
 age=>sub{my $n=whole_in($_[0],0,130);[map {B($n>=$_->[0]&&$n<$_->[1])} [19,80],[18,80],[20,65],[19,65]]},
 screening=>sub{my(undef,$s,$o)=map {maybe($_,\&flag)} arity($_[0],3);defined $s&&defined $o?I(1+2*!$s+!$o):undef},
 a02=>sub{my($a,$k,$r)=codes($_[0],3,5);[flip($a,5),flip($k,5),flip($r,5),defined $a&&defined $r?B($a>=4&&$r>=4):undef]},
 companions=>sub{my @x=map {$_==8?2:$_} ranking($_[0],12);my %h=map {$_=>1} @x;[I($x[0]),Is(sort {$a<=>$b} keys %h)]},
 concordance=>sub{my @r=arity($_[0],3);my @o;for my $i(0..2){my $top=(12,20,25)[$i];my($row,$want)=arity($r[$i],2);my @x=ranking($row,$top);my $last=$top+!$i;my $w=whole_in($want,1,$last);
   if($w==$last||!$i&&$w==6){push @o,undef;next}$w-- if !$i&&$w>6;push @o,$x[0]==$w?2:(grep {$_==$w} @x)?1:0}
  Is(@o,(grep {!defined} @o)?undef:total(@o))},
 gap=>sub{my($m,$w,$s)=wholes($_[0],3,0,1000);[I($w-$m),B(abs($w-$m)==$s)]},
 a11=>sub{my($why,$v)=arity($_[0],2);if(whole_in($why,1,9)==9){need(isnull($v));return undef}my @x=codes($v,9,5);[[(map {/[1346]/?flip($x[$_-1],5):I($x[$_-1])} 1,2,3,4,6,7,8)],yes($x[4],sub{$_[0]==2})]},
 chronic=>sub{my @x=codes($_[0],13,2);my $yes=grep {defined&&$_==2} @x;my $open=grep {!defined} @x;Is(map {$_>4?4:$_} $yes,$yes+$open)},
 c3=>sub{my @x=codes($_[0],11,4);my $look=yes(splice(@x,5,1),sub{$_[0]==3});return [undef,undef,$look] if grep {!defined} @x;my $raw=total(@x);[I($raw),I($raw+10-2*($x[4]+$x[7])),$look]},
 loneliness=>sub{[map {flip($_,4)} codes($_[0],3,4)]},
 support=>sub{my @v=arity($_[0],4);[map {my @from=$_<3?(0,1,3,5,10):(0,1,3,6,11,21);my $k=code($v[$_],1,scalar @from);defined $k?Is($from[$k-1],$k==@from?undef:$from[$k]-1):undef} 0..3]},
 indicators=>sub{my @v=arity($_[0],14);my @top=(-5,-5,-5,-5,10,-4,4,-5,5,5,5,6,10,-5);       # minus: reversed
  [map {my $t=abs $top[$_];my $x=code($v[$_],$t==10?0:1,$t);$top[$_]<0?flip($x,$t):I($x)} 0..13]},
 external=>sub{my @x=codes($_[0],3,5);[map {flip($_,5)} @x[2,0,1]]},
 directions=>sub{my @r=arity($_[0],4);my @sign=(1,-1,1,1,1,-1,-1);my @o;for my $i(0..3){my @x=wholes($r[$i],7,-1,1);for my $j(0..6){push @o,Is($i+1,(1,2,3,4,6,7,8)[$j]) if $x[$j]!=($i?-1:1)*$sign[$j]}}\@o},
 targeted=>sub{my($s,$o,$c,$m)=wholes($_[0],4,0,1000);[I($s-$m),I($o-$m),I($c-$m),B($c>200)]},
 paths=>sub{my($d,@x)=wholes($_[0],5,-10000,10000);my($p,$q)=($x[0]*$x[1],$x[2]*$x[3]);Is(100*$d,$p,$q,$p+$q,100*$d+$p+$q)}
);
for my $f(values %survey){my $g=$f;$f=sub{my($v)=arity($_[0],1);$g->($v)}}

my %episodes=(
 classify=>sub{my($k,$d)=arity($_[0],2);$k=whole_in($k,1,6);my @d=map {maybe($_,\&flag)} arity($d,3);my $like=join '',map {defined $_?$_:'.'} @d;my @w=grep {/\A$like\z/} map {sprintf '%03b',$_} 0..7;
  my($low,$high)=(sort map {tr/1//} @w)[0,-1];O(group=>S((qw(alone close close organized organized),undef)[$k-1]),possible=>words(@w),lower=>I($low),upper=>I($high),overlap=>[B($low>=2),B($high>=2)])},
 compare=>sub{my($v)=arity($_[0],1);my @x=wholes($v,3,-10000,10000);O(direction=>Is(map {$_<=>0} @x),residual=>I(total(@x)))}
);

sub kind {my($partner,$child,$other)=@_;($partner?1:5)+($child?1:0)+($other?2:0)}
sub change {my($i,$j)=@_;$i!=1&&$i!=5?3:$i==$j?0:$i==1&&$j==5?2:1}
sub home {my @x=wholes($_[0],4,0,10000);need($x[0]<2);[1+total(@x),kind($x[0],$x[1],$x[2]+$x[3]),@x[2,3]]}
sub between {my($u,$v)=@_;my($i,$j)=($u->[1],$v->[1]);my $s=change($i,$j);my $more=$i==$j?0:"$i$j" eq '21'?2:"$i$j"=~/\A(?:24|68)\z/&&$v->[2]&&!$v->[3]?1:$s;Is($v->[0]-$u->[0],$i,$j,$s,$more)}
sub fraction {my($n,$d)=@_;my($g,$r)=(abs $n,$d);($g,$r)=($r,$g%$r) while $r;Is($n/$g,$d/$g)}
my %plot=('complexity 1'=>[[0,-2,4],[0,-9,22],[0,-8,-29],[0,0,0],[0,0,0]],'complexity 2'=>[[0,1,11],[0,-11,23],[0,0,-19],[0,-16,-12],[0,-23,-42]],
 'size 1'=>[[0,-3,3],[0,-8,22],[0,-8,-29],[0,0,0],[0,0,0]],'size 2'=>[[0,0,9],[0,-11,22],[0,1,-18],[0,-15,-17],[0,-24,-36]]);
sub plot {my $k=text($_[0]);my $m=whole_in($_[1],1,2);my $c=$plot{"$k $m"};need($c);($c,$m-1)}
my %homes=(
 living=>sub{my @v=arity($_[0],3);I((grep {!isbool($_)} @v)?0:kind(map {flag($_)} @v))},
 change=>sub{my @v=arity($_[0],2);I((grep {!is_whole($_,1,8)} @v)?4:change(map {$_->{v}} @v))},
 roster=>sub{my($v)=arity($_[0],1);Is(@{home($v)}[0,1])},
 observed=>sub{between(map {home($_)} arity($_[0],2))},
 panel=>sub{my @w=map {[map {[str($_->[0]),home($_->[1])]} keyed($_,2)]} arity($_[0],2);my @h=map {+{map {@$_} @$_}} @w;my @k=map {[map {$_->[0]} @$_]} @w;
  [[map {[S($_),between($h[0]{$_},$h[1]{$_})]} grep {$h[1]{$_}} @{$k[0]}],words(grep {!$h[1]{$_}} @{$k[0]}),words(grep {!$h[0]{$_}} @{$k[1]})]},
 needs=>sub{my @x=map {my($a1,$b1)=arity($_,2);my($n,$d)=(code($a1,-10000000,10000000),code($b1,1,10000000));defined $n&&defined $d?[$n,$d]:undef} arity($_[0],2);my($u,$v)=@x;
  [(map {$_?fraction(@$_):undef} @x),$u&&$v?fraction($v->[0]*$u->[1]-$u->[0]*$v->[1],$u->[1]*$v->[1]):undef,(map {$_?B($_->[0]<$_->[1]):undef} @x)]},
 trend=>sub{my($v)=arity($_[0],1);my($n,$c,$late)=wholes($v,3,1,10000000);Is((map {floor((2000*$late+$_)/(2*$_))-1000} $n,$c),100*$c-112*$n)},
 totals=>sub{my($n,$r)=arity($_[0],2);my @n=wholes($n,3,0,1000000);my @r=wholes($r,3,0,1000);my $all=total(@n);need($all>0);Is($all,$n[1]+$n[2],percent($n[1]+$n[2],$all),$r[1]+$r[2],total(@r)-1000)},
 relative_deltas=>sub{my($v)=arity($_[0],1);my($s,$lo,$hi)=wholes($v,3,-10000,10000);Is($lo<=>0,$lo-$s,$hi-$s)},
 linear=>sub{my($axis,$model,$v)=arity($_[0],3);my($c,$later)=plot($axis,$model);my @v=arity($v,10);my @range=([0,2],[0,2],[0,2],[0,130],[0,1],[0,1],[-10000,10000],[-100,100],[0,1],[1,10000]);
  my($m,$s,$g,$age,$female,$college,$base,$health,$worse,$size)=map {whole_in($v[$_],@{$range[$_]})} 0..9;
  I(100*(674-3*$later+$c->[0][$m]+$c->[1][$s]+$c->[2][$g]+($m?$c->[2+$m][$g]:0)-$age-9*$female+32*$college+9*$health-9*$worse+(2+$later)*$size)+39*$base)},
 comparisons=>sub{my($axis,$model,$g,$m)=arity($_[0],4);my($c,$later)=plot($axis,$model);$g=whole_in($g,0,2);$m=whole_in($m,1,2);my $extra=$c->[2+$m][$g];my $in=$c->[0][$m]+$extra;Is($later&&$g?$extra:undef,$in,$c->[2][$g]+$in,$c->[2][$g]+$extra)},
 percentage=>sub{my($v)=arity($_[0],1);I(floor(1000*(exp(whole_in($v,-500,500)/100)-1)+.5))}
);

my %group=(H08=>\%one,H09=>\%two,H12=>\%three,nested=>\%four,scale=>\%scale,H31=>\%survey,H33=>\%episodes,H34=>\%homes);
run(map {my $ops=$group{$_};("contrast.$_"=>sub{my($k,$p)=arity(shift,2);my $f=$ops->{str($k)};need($f);$f->($p)})} keys %group);
