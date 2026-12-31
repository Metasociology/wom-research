# Fourteen comparisons of health studies. A request is [operation, parameters].
use strict;use warnings FATAL=>'all';no warnings 'recursion';use Kit;use Args;use List::Util qw(max min first);
sub wide {number($_[0],-1e300,1e300)}
sub code {my $d=number(@_);need($d==int $d);$d}
sub some {my($v,$lo,$hi)=@_;isnull($v)?undef:code($v,$lo,$hi)}
sub printed {my($v,$k)=@_;my $x=number($v,-1e6,1e6);need(sprintf('%.0f',$x*10**$k)/10**$k==$x);$x}
sub less {exact($_[0],1,$_[1],-1)}
sub oneof {my($v,@w)=@_;my $s=text($v);need(scalar grep {$_ eq $s} @w);$s}
sub star {$_[0]=~/\A\*/?1:0}
sub marked {my($v,$plus)=@_;my($x,$m)=arity($v,2);[wide($x),oneof($m,'','*','**','***',$plus?'+':())]}
# Rows of name and f(value) of an object, whose names must not be empty.
sub table {my($v,$f)=@_;my $m=obj($v);map {need(length);[$_,$f->($m->{$_})]} sort keys %$m}
sub half_up {my($x,$y)=@_;my $n=2*$x+$y;($n-$n%(2*$y))/(2*$y)}
sub rs {[map {R($_)} @_]}
sub is {[map {I($_)} @_]}
# loose gives null for a value that the rule refuses.
sub one {my $f=shift;sub{my($v)=arity($_[0],1);$f->($v)}}
sub all_of {my($n,$f)=@_;sub{$f->(arity($_[0],$n))}}
sub loose {my($n,$f)=@_;sub{my @p=arity($_[0],$n);my $r=eval{$f->(@p)};if($@){die $@ unless $@ eq "reject\n";return undef}$r}}

my %h01=(marks=>one(sub{
 my @r=map {marked($_)} arity($_[0],4);my @up=map {$_->[0]>0&&star($_->[1])} @r[1..3];my $both=$up[0]&&$up[1];
 [B(star($r[0][1])),(map {B($_)} @up),undef,O('1a'=>$both?B(1):undef,'1b'=>$both?B(0):undef)]
}));
my %h03=(deficit=>one(sub{my @x=map {printed($_,5)} arity($_[0],6);[B($x[0]<0&&$x[1]<0&&$x[2]>0),R(exact($x[2],1,$x[3],1)),B($x[4]<0),B($x[5]>0)]}),
 family=>one(sub{my($men,$women)=map {whole($_)} arity($_[0],2);I($women-$men)}));
my %h07=(means=>one(sub{my @x=map {printed($_,6)} arity($_[0],4);my($c,$d)=(less(@x[1,0]),less(@x[3,2]));[R($c),R($d),B(abs $d>abs $c)]}),
 lost=>one(sub{my($n,$c,$d)=arity($_[0],3);[I(code($n,0,1e7)),R(number($c,0,100)),R(number($d,0,100)),undef]}));
my %h10=(dimensions=>one(sub{my($p,$q,@n)=(arity($_[0],5))[3,4,0..2];@n=map {whole($_)} @n;($p,$q)=(number($p),number($q));
 [I(total(@n)),B($p>0&&$q<0),B(abs $p<1&&abs $q<1),undef,"@n" eq '5 3 5'?[map {S($_)} qw(PRQ NRQ shared_activities)]:undef]}));
my %h13=(single=>loose(2,sub{my($x,$m)=@{marked($_[0])};my $u=oneof($_[1],'IRR','B');my $line=$u eq 'IRR'?1:0;need(!$line||$x>0);[S($u),R($x),S($m),S($x==$line?'equal':$x>$line?'above':'below'),undef]}),
 pairs=>one(sub{my %t=map {$_->[0]=>$_->[1]} table($_[0],\&marked);my @out;
  for my $k(keys %t){need($k=~m{\A[MF]/(?:.*/)?(IRR|B)\z}s);need($t{$k}[0]>0) if $1 eq 'IRR'}
  for my $k(sort grep {/\AM/} keys %t){my $z=substr $k,2;need(exists $t{"F/$z"});push @out,$z,[S($t{$k}[1]),S($t{"F/$z"}[1]),undef]}O(@out)}));

my @place=qw(street park high center);
sub site {my($v,$lo,$hi)=@_;my($id,$p,$n,$k)=arity($v,4);[code($id,$lo,$hi),oneof($p,@place),some($n,1,50),code($k,0,6)]}
sub places {
 my($rows,$join,$total)=@_;my @s=map {site($_,1,26)} lst($rows);need(@s>0);uniq(map {$_->[0]} @s);my %g;push @{$g{$join&&$_->[1] eq 'center'?'high':$_->[1]}{sites}},$_ for @s;
 for my $g(values %g){my @n=map {$_->[2]} @{$g->{sites}};$g->{known}=total(grep {defined} @n);$g->{blank}=grep {!defined} @n;$g->{marks}=total(map {$_->[3]} @{$g->{sites}});$g->{count}=@n;$g->{people}=$g->{blank}?undef:$g->{known}}
 my $t=some($total,1,50);if(defined $t){my $g=$g{park};need($g);need($g->{blank}?$t>=$g->{known}+$g->{blank}:$t==$g->{known});$g->{people}=$t}\%g
}
sub each_place {my($g,$f)=@_;O(map {$_=>$f->($g->{$_})} sort keys %$g)}
my %h15=(
 sites=>all_of(3,sub{each_place(places($_[0],flag($_[1]),$_[2]),sub{my $g=shift;my $n=$g->{count};[I($n),I($g->{marks}),R($g->{marks}/$n),I(scalar grep {$_->[3]>2} @{$g->{sites}}),I($g->{known}),I($g->{blank}),R(defined $g->{people}?$g->{people}/$n:undef)]})}),
 figure=>all_of(3,sub{each_place(places($_[0],flag($_[1]),$_[2]),sub{my $g=shift;[R(half_up(100*$g->{marks},$g->{count})/100),R(defined $g->{people}?half_up(10*$g->{people},$g->{count})/10:undef)]})}),
 people=>all_of(2,sub{my($rows,$total)=@_;my $m=places($rows,1,$total);need(isnull($total)||$m->{park}{blank}==1);
  each_place($m,sub{my $g=shift;my $all=$g->{people};return [undef,undef] unless defined $all;[I(total(map {$_->[3]*($_->[2]//$all-$g->{known})} @{$g->{sites}})),I($all)]})}),
 layout=>one(sub{layout(arity($_[0],2))}),agree=>all_of(2,sub{agree(map {[map {site($_,0,999999999)} lst($_)]} @_)}));
sub near {abs($_[0]-$_[1])<$_[2]}
sub cell {my($row,$x)=@_;my @w=grep {near($_->[0],$x,.2)} @$row;return undef unless @w;need(@w==1&&$w[0][2]=~/\A[0-9]+\z/);$w[0][2]+0}
sub layout {
 my @page=map {my @w=map {my($x,$y,$t)=arity($_,3);[number($x,-1e6,1e6),number($y,-1e6,1e6),text($t)]} lst($_);need(@w>0);\@w} @_;
 my $only=sub{my $t=shift;my @h=grep {$_->[2] eq $t} @{$page[0]};need(@h==1);$h[0]};my($a0,$z)=map {$only->($_)} qw(A SUM);
 my($ux,$uy)=map {($z->[$_]-$a0->[$_])/6} 0,1;my $size=$ux**2+$uy**2;need($size>0);
 # Moves A to zero and turns the page so that one step to the right is the distance of two columns.
 my $turn=sub{my($x,$y,$t)=@{$_[0]};$x-=$a0->[0];$y-=$a0->[1];[($x*$ux+$y*$uy)/$size,($y*$ux-$x*$uy)/$size,$t]};
 my @column=map {$turn->($only->($_))} qw(A B C D E F SUM);need(near($column[$_][0],$_,.2)&&abs($column[$_][1])<.15) for 0..6;my($count,$place)=map {$turn->($only->($_))->[0]} 'Participants','Gathering/interview';
 $_=[map {$turn->($_)} @$_] for @page;my @left=map {$_->[0]} grep {$_->[2] eq 'location'&&$_->[0]<$count} @{$page[0]};need(@left==1&&$left[0]<$count-1&&$count<-1&&$column[6][0]+2<$place);
 my %kind=('Public park'=>'park','Park (in high-rise)'=>'high','Senior center'=>'center','Neighborhood street'=>'street');my @out;
 for my $k(0,1){my @at=grep {$_->[2]=~/\A[0-9]+\z/&&near($_->[0],$left[0],.2)&&($k||$_->[1]>.2)} @{$page[$k]};need(@at>0);
  for my $at(@at){need($at->[2]<1e9);my @row=grep {near($_->[1],$at->[1],.16)} @{$page[$k]};my $n=cell(\@row,$count);need(!defined $n||$n>=1&&$n<=50);
   my @m=grep {defined} map {cell(\@row,$_->[0])} @column[0..5];need(!grep {$_!=1} @m);my $sum=cell(\@row,$column[6][0]);need(defined $sum&&$sum==@m);
   my $name=$kind{join ' ',map {$_->[2]} sort {$a->[0]<=>$b->[0]} grep {near($_->[0],$place,1.28)} @row};need($name);push @out,[$at->[2]+0,$name,$n,$sum]}}
 use sort 'stable';[map {[I($_->[0]),S($_->[1]),I($_->[2]),I($_->[3])]} sort {$a->[0]<=>$b->[0]} @out]
}
sub agree {
 my @u=@{$_[0]};my @v=@{$_[1]};my @i=map {$_->[0]} @u;my @j=sort {$a<=>$b} map {$_->[0]} @v;uniq(@j);need("@i" eq join ' ',sort {$a<=>$b} @i);my(%i,%j);$i{$_}++ for @i;$j{$_}++ for @j;my @once=sort {$a<=>$b} keys %i;
 return [S('sites'),I(scalar @i),I(scalar @j),is(grep {!$i{$_}} @j),is(grep {!$j{$_}} @once),is(grep {$i{$_}>1} @once)] if "@i" ne "@j";my %row=map {$_->[0]=>$_} @v;
 for my $r(@u){my $s=$row{$r->[0]};return [S('cell'),I($r->[0]),S('place'),S($r->[1]),S($s->[1])] if $r->[1] ne $s->[1];return [S('cell'),I($r->[0]),S('participants'),I($r->[2]),I($s->[2])] if ($r->[2]//0)!=($s->[2]//0);return [S('cell'),I($r->[0]),S('SUM'),I($r->[3]),I($s->[3])] if $r->[3]!=$s->[3]}
 undef
}

my %h16=(visits=>one(sub{my($x,$m,$w)=arity($_[0],3);[B(wide($x)<0),B(star(oneof($m,'','*','**','***'))),S(oneof($w,'2weeks','12months'))]}));
sub five {[map {marked($_,1)} arity($_[0],5)]}
sub signs {my($r,$more)=@_;my @x=map {$_->[0]} grep {star($_->[1])||$more&&$_->[1] eq '+'} @$r;[B(scalar grep {$_<0} @x),B(scalar grep {$_>0} @x)]}
my %h22=(domains=>loose(2,sub{signs(five($_[0]),flag($_[1]))}),
 tally=>one(sub{my @t=table($_[0],\&flag);my $yes=grep {$_->[1]} @t;is($yes,@t-$yes)}),
 groups=>all_of(2,sub{my %said=map {$_->[0]=>B($_->[1])} table($_[1],\&flag);O(map {$_->[0]=>[signs($_->[1],0),signs($_->[1],1),$said{$_->[0]}]} table($_[0],\&five))}));
my %h24=(age=>all_of(2,sub{my($x,$y)=map {oneof($_,'lower','higher')} @_;[B($x ne $y),undef]}),
 facets=>one(sub{O(map {@$_} table($_[0],sub{[map {my($n,$x,$m)=@$_;wide($x);star(oneof($m,'','*','**','***'))?S(str($n)):()} keyed($_[0],3)]}))}));
# Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
my %retired=('main_FE nonretired'=>[0,0,0],'main_FE not_retired'=>[0,0,0],'main_FE retired'=>[1457,4622,1525],'restricted_three worker'=>[0,0,0],'restricted_three retired'=>[1515,3513,1418],'restricted_three seeker'=>[1063,9380,1501]);
my %h26=(comparison=>loose(3,sub{my($m,$x,$y)=map {text($_)} @_;my($c,$d)=map {$retired{"$m $_"}} $x,$y;need($c);need($d);rs(map {($c->[$_]-$d->[$_])/1e4} 0..2)}),
 labels=>one(sub{my($x,$y,$z)=map {wide($_)} arity($_[0],3);[map {S($_)} $x>0?'exercise_up':'exercise_not_up',$y>0?'depression_up':'depression_not_up',$z>0?'health_worse':$z<0?'health_better':'unchanged']}),
 direction=>all_of(3,sub{my($c,$good,$bad)=map {number($_)} @_;need($good!=$bad);S($c==0?'unchanged':$c*($bad<=>$good)>0?'health_worse':'health_better')}));
my %h27=(care=>all_of(2,sub{my($f,$m,$g,$n)=map {number($_,0,168)} map {arity($_,2)} @_;my($w,$h)=(less($g,$f),less($n,$m));O(gap=>rs(less($m,$f),less($n,$g)),change=>rs($w,$h),growth=>[ratio($w,$f),ratio($h,$m)],ratio=>[ratio($m,$f),ratio($n,$g)])}));
my %h28=(margin=>loose(1,sub{my @g=map {[map {code($_,-1000,1000)} arity($_,4)]} lst($_[0]);need(@g==1||@g==2);
 for my $x(@g){my @at=(0,@$x[0,2],$x->[2]+$x->[1]);need($x->[1]-$x->[0]==$x->[3]-$x->[2]&&max(@at)-min(@at)<=1000)}
 my @m=map {my $i=$_;total(map {$_->[$i]} @g)/@g} 0..3;my @s=map {abs} @m;[rs(@m),R(($s[0]+$s[1]-$s[2]-$s[3])/2),B(min(@s[0,1])>max(@s[2,3]))]}));
my %h29=(printed=>loose(4,sub{my($r,$c,$x,$y)=((map {maybe($_,\&flag)} @_[0,1]),map {some($_,1,5)} @_[2,3]);my $k=defined $x&&defined $y?($x<=3)+($y<=3):undef;
  [I($k),S(!defined $r?undef:$r?'rested':$c&&defined $k?(qw(risk border insufficient))[$k]:undef)]}),
 strata=>loose(3,sub{my($r1,$s1,$r2,$s2,$m)=map {code($_,0,100)} arity($_[0],2),arity($_[1],2),$_[2];is($r1-$m,$s2-$m,$s2-$r1,$r2-$r1,$s2-$s1)}),
 risk_gap=>loose(1,sub{my($x,$y)=map {code($_,0,1000)} arity($_[0],2);I($x-$y)}),
 rest=>one(sub{my($u,$v)=map {[map {whole($_)} arity($_,3)]} arity($_[0],2);my @n=(total(@$u),@$v);my $all=total(@n);need($all>0);is(@n,map {half_up(1000*$_,$all)} @n)}));
my $class=loose(1,sub{my($size,$x,$m,$ref,$model,$n)=arity($_[0],6);[number($size,1,5),wide($x),star(oneof($m,'','*','**','***')),str($ref),str($model),code($n,1,9007199254740991)]});
my %h30=(classes=>all_of(2,sub{my($x,$y)=map {$class->({t=>'l',v=>[$_]})} @_;return undef unless $x&&$y&&$x->[3] eq $y->[3]&&$x->[4] eq $y->[4]&&$x->[5]==$y->[5];
 printed(at($_,1),8) for @_;[B($x->[0]<$y->[0]&&$x->[1]<$y->[1]),B($x->[2]),B($y->[2]),R(less($x->[1],$y->[1])),undef]}));

my %group=(H01=>\%h01,H03=>\%h03,H07=>\%h07,H10=>\%h10,H13=>\%h13,H15=>\%h15,H16=>\%h16,H22=>\%h22,H24=>\%h24,H26=>\%h26,H27=>\%h27,H28=>\%h28,H29=>\%h29,H30=>\%h30);
run(map {my $ops=$group{$_};("contrast.$_"=>sub{my($k,$p)=arity(shift,2);my $f=$ops->{str($k)};need($f);$f->($p)})} keys %group);
