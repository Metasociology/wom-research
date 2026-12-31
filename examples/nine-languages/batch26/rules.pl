# Nineteen claims about citations and journals. A request is [operation, parameters]. All parameters are whole numbers.
use strict;use warnings FATAL=>'all';no warnings 'recursion';use Kit;use Args;use List::Util qw(max min first sum0 any all product);use POSIX qw(floor ceil);use Math::BigInt;
sub code {my($v,$lo,$hi)=@_;my $d=number($v,$lo//0,$hi//1e6);need($d==int $d);int $d}
sub sized {my($v,$lo,$hi)=@_;my @l=lst($v);need(@l>=$lo&&@l<=$hi);@l}
sub li {my($v,$a,$b,$lo,$hi)=@_;map {code($_,$lo,$hi)} sized($v,$a,$b)}
sub table {my($v,$a,$b,$n,$lo,$hi)=@_;map {[li($_,$n,$n,$lo,$hi)]} sized($v,$a,$b)}
sub is {[map {I($_)} @_]}
sub rs {[map {R($_)} @_]}
sub ss {[map {S($_)} @_]}
sub div {my($x,$y)=@_;($x-$x%$y)/$y}
sub up {-div(-$_[0],$_[1])}
sub gcd {my($x,$y)=@_;($x,$y)=($y,$x%$y) while $y;abs $x}
sub frac {my($x,$y)=@_;my $g=gcd(abs $x,$y);$y==$g?''.$x/$g:$x/$g.'/'.$y/$g}
sub weighted {my $s=0;$s+=($_+1)*$_[$_] for 0..$#_;$s}
# a/b prints as p thousandths. Both half units are allowed.
sub rounded {my($x,$y,$p)=@_;(2*$p-1)*$y<=2000*$x&&2000*$x<=(2*$p+1)*$y}
sub root {my($x,$y,$p)=@_;my($v,$lo,$hi)=(4000000*$x,max(0,2*$p-1),2*$p+1);$lo*$lo*$y<=$v&&$v<=$hi*$hi*$y}

my @share=(20160,6720,1680,336,56,8,1); # 8!/(size+1)!
sub cells {my($n,$m,$s,$d)=@_;grep {root($_*($n-$_),$n*($n-$d),$s)} max(0,up((2*$m-1)*$n,2000))..min($n,div((2*$m+1)*$n,2000))}
sub tables {
 my($n,$m,$s,$mean,$sd)=@_;$n=code($n,2,30000);my @m=li($m,2,7,0,1000);my @s=li($s,2,7,0,1000);need(@m==@s);($mean,$sd)=(code($mean,0,7000),code($sd,0,3000));my(@counts,@q);
 my @all=map {my $d=$_;[map {[cells($n,$m[$_],$s[$_],$d)]} 0..$#m]} 0,1;for(@all){my($h,@t)=@$_;need(product(map {scalar @$_} @t)<=50000)}
 for my $d(0,1){
  my($h,@t)=@{$all[$d]};my %h=map {$_=>1} @$h;my @part=([$n,0,0,0]); # people left, sum, squares and shares
  for my $i(1..@t){my $w=$i+1;@part=map {my $x=$_;map {[$x->[0]-$_,$x->[1]+$w*$_,$x->[2]+$w*$w*$_,$x->[3]+$share[$i]*$_]} @{$t[$i-1]}} @part}
  my @ok=grep {my($k,$a,$b)=@$_;$h{$k}&&rounded($a+$k,$n,$mean)&&root(($b+$k)*$n-($a+$k)**2,$n*($n-$d),$sd)} @part;push @counts,scalar @ok;push @q,map {$_->[3]+$share[0]*$_->[0]} @ok;
 }
 [is(@counts),map {@q?S(frac($_,40320*$n)):undef} min(@q),max(@q)]
}
my %order=(cells=>[4,sub{my($n,$m,$s,$d)=@_;$n=code($n,1,30000);$d=bit($d);need($n>$d);is(cells($n,code($m,0,1000),code($s,0,1000),$d))}],
 ordered=>[1,sub{my @x=li($_[0],1,7);need(any {$_} @x);S(frac(total(map {$x[$_]*$share[$_]} 0..$#x),40320*total(@x)))}],tables=>[5,\&tables]);

sub parts {my($p,$a,$c,$r)=@_;my @p=li($p,1,8,1,1000);my @a=li($a,1,8,-1000,1000);my @c=li($c,1,8,-1000,1000);need(@p==@a&&@a==@c&&2*abs(total(@p)-1000)<=@p);(\@p,\@a,\@c,code($r,-1000,1000))}
# The least and the most when every printed number may be off by half a unit, in units of 1/8,000,000,000.
sub band_ {my($p,$x,$y)=@_;my @out=(0,0);for my $i(0..$#$p){my @z;for my $s(-1,1){for my $t(-1,1){push @z,(2000-2*$p->[$i]+$s)*(2*$x->[$i]+$t)*(2*$y->[$i]+$_) for -1,1}}$out[0]+=min(@z);$out[1]+=max(@z)}@out}
sub residual {my($p,$a,$c,$r)=parts(@_);my $w=sub{my($x,$y)=@_;total(map {(1000-$p->[$_])*$x->[$_]*$y->[$_]} 0..$#$p)};my($va,$vc)=map {1e9-$w->($_,$_)} $a,$c;need($va>0&&$vc>0);R(($r*1e6-$w->($a,$c))/sqrt($va*$vc))}
sub interval {
 my($p,$a,$c,$r)=parts(@_);my @x=band_($p,$a,$c);my @rest=((2*$r-1)*4e6-$x[1],(2*$r+1)*4e6-$x[0]);my($va,$vc)=map {[map {8e9-$_} reverse band_($p,$_,$_)]} $a,$c;need($va->[0]>0&&$vc->[0]>0);
 my($small,$large)=map {sqrt($va->[$_]*$vc->[$_])} 0,1;my @e=($rest[0]/($rest[0]<0?$small:$large),$rest[1]/($rest[1]>0?$small:$large));
 O(cross=>is(@x),rest=>is(@rest),va=>is(@$va),vc=>is(@$vc),ends=>rs(@e),outward=>is(floor($e[0]*1000),ceil($e[1]*1000)))
}
my %pooled=(residual=>[4,\&residual],interval=>[4,\&interval]);

sub fill {my($people,$more,@tail)=@_;my $second=$more-total(map {($_+2)*$tail[$_]} 0..$#tail);my @r=($people-$second-total(@tail),$second,@tail);need(min(@r)>=0);is(@r)}
sub fields {
 my @f=map {my($a,$b)=map {[li($_,1,7)]} arity($_,2);need(@$a==@$b);my @z=map {$a->[$_]+$b->[$_]} 0..$#$a;need(total(@z)>0);{z=>\@z,m=>total(@z),u=>total(@$a),v=>weighted(@z),ss=>total(map {($_+1)**2*$z[$_]} 0..$#z),sa=>weighted(@$a)}} sized($_[0],1,8);
 need((all {@{$_->{z}}==@{$f[0]{z}}} @f)&&total(map {$_->{m}} @f)<=1e6);@f
}
sub corr {my($top,$x,$y)=@_;$x==0||$y==0?undef:R($top/sqrt($x*$y))}
sub within {
 my @q=map {my($m,$u,$v)=@$_{qw(m u v)};[$u*($m-$u),$m*$_->{ss}-$v*$v,$m*$_->{sa}-$u*$v,$m]} fields(@_);
 my @s=map {my $i=$_;total(map {div($_->[$i],$_->[3])} @q)+summed(map {$_->[$i]%$_->[3]/$_->[3]} @q)} 0..2;O(within=>[map {corr(@$_[2,0,1])} @q],pooled=>corr(@s[2,0,1]),scatter=>rs(@s))
}
sub margins {
 my @f=fields(@_);my($n,$a,$s,$ss,$sa)=map {my $k=$_;total(map {$_->{$k}} @f)} qw(m u v ss sa);my($va,$vs)=($a*($n-$a),$n*$ss-$s*$s);my @own=map {$_->{m}*($n-$_->{m})} @f;
 O(n=>I($n),sizes=>[map {my $i=$_;I(total(map {$_->{z}[$i]} @f))} 0..$#{$f[0]{z}}],first=>I($a),total=>I($s),both=>corr($n*$sa-$a*$s,$va,$vs),
  fields=>[map {my $x=$f[$_];[R($x->{m}/$n),corr($n*$x->{u}-$a*$x->{m},$va,$own[$_]),corr($n*$x->{v}-$s*$x->{m},$vs,$own[$_])]} 0..$#f],pairs=>[map {my $i=$_;map {corr(-$f[$i]{m}*$f[$_]{m},$own[$i],$own[$_])} 0..$i-1} 0..$#f])
}
my %worlds=(rows=>[6,sub{my($n,$a,$c,$d)=map {whole($_)} @_[0,1,2,5];my @hi=li($_[3],1,5);my @lo=li($_[4],1,5);need(@hi==@lo);[fill($a,$d,@hi),fill($n-$a,$c-$n-$d,@lo)]}],within=>[1,\&within],margins=>[1,\&margins]);

sub four {my($s,$ns,$i,$ni)=@_;my @v=(whole($s),code($ns,1),whole($i),code($ni,1));need($v[0]<=$v[1]&&$v[2]<=$v[3]);@v}
sub gap {my($s,$ns,$i,$ni)=@_;$s*$ni-$i*$ns}
# The smallest contrast after exactly k changes of records of the second group, or nothing.
sub worst {
 my($s,$ns,$i,$ni,$k,$rule)=@_;my $least=max($rule eq 'any'?0:1,$k-($ni-$i));return undef if $least>$k||$least>$i;
 if($rule eq 'kept'){return $k>=$ni?undef:gap($s+$least,$ns+$k,$i-$least,$ni-$k)}
 # x of the q records that move and z of the others are a yes before the change.
 min(map {my $q=$_;my $x=min($q,$least);my $z=$least-$x;gap($s,$ns+$q,$i-$x-$z+($k-$q-$z),$ni-$q)} 0..min($k,$ni-1))
}
sub rule {my $s=text($_[0]);need($s eq 'any'||$s eq 'one'||$s eq 'kept');$s}
my %contrast=(contrast=>[4,sub{I(gap(four(@_)))}],shares=>[5,sub{my $n=code(pop,1,2e6);my($s,$ns,$i,$ni)=my @v=four(@_);need($n>=$ns&&$n>=$ni);[I(gap(@v)),S("$s/$ns"),S("$i/$ni"),S(($s-$i)."/$n"),R(100*gap(@v)/($ns*$ni))]}]);
my %floor=(floor=>[6,sub{my($k,$r)=splice @_,4;I(worst(four(@_),code($k,0,30),rule($r)))}],turning=>[5,sub{my $r=rule(pop);my @v=four(@_);I(first {my $w=worst(@v,$_,$r);defined $w&&$w<0} 0..30)}]);
my %move=(move=>[5,sub{my $m=whole(pop);my($s,$ns,$i,$ni)=four(@_);need($m<=$ni-$i&&$m<$ni);[S($s.'/'.($ns+$m)),S($i.'/'.($ni-$m)),I(gap($s,$ns+$m,$i,$ni-$m))]}],
 least=>[4,sub{my($s,$ns,$i,$ni)=my @v=four(@_);return undef unless $s+$i;my $m=max(0,div(gap(@v),$s+$i)+1);$m<=$ni-$i&&$m<$ni?I($m):undef}]);

sub without {my @g=li($_[0],2,100,-4,4);my @r=map {total(@g)-$_} @g;O(mean=>S(frac(total(@g),scalar @g)),without=>ss(map {frac($_,$#g)} @r),signs=>[map {my $s=$_;I(scalar grep {($_<=>0)==$s} @r)} -1..1])}
sub splits {
 my @g=li($_[0],2,50,-4,4);need(@g%2==0);my $n=@g/2;my @ways=({0=>1},map {{}} 1..$n);for my $v(@g){for my $k(reverse 1..$n){$ways[$k]{$_+$v}+=$ways[$k-1]{$_} for keys %{$ways[$k-1]}}}
 my $w=$ways[$n];O(values=>[map {[S(frac(2*$_-total(@g),$n)),I($w->{$_})]} sort {$a<=>$b} keys %$w],all=>I(total(values %$w)))
}
my %pairs=(compare=>[2,sub{my @g=table($_[0],2,50,2,1,5);my @f=map {flag($_)} arity($_[1],scalar @g);need(2*total(@f)==@f);S(frac(total(map {($f[$_]?1:-1)*($g[$_][0]-$g[$_][1])} 0..$#g),@g/2))}],splits=>[1,\&splits]);

sub half_up {my($x,$y)=@_;div(2*$x+$y,2*$y)}
sub groups {my @g=table($_[0],1,60,5,0,1000);for(@g){my($t,$d,$n,$r,$m)=@$_;need($t<=2&&$d<=3&&$n>=1&&$n<=5&&$r<=$n&&$m>=1&&($d<3||$n==2&&$r==2))}uniq(map {"@$_[0..3]"} @g);@g}
sub some {total(map {$_->[4]} grep {$_->[3]} @_)}
sub features {my @g=groups(@_);my @v=(0)x26;for(@g){my($t,$d,$n,$r,$m)=@$_;$v[$n-1]+=$m;for my $at(5+3*$t,14+3*$d){$v[$at]+=$m;$v[$at+1]+=$m*$n;$v[$at+2]+=$m*$r}}O(with=>I(some(@g)),vector=>is(@v))}
sub seats {my($both,$start,$count,@e)=@_;my @more=map {my $k=$_;map {$start+$_} grep {$e[$_]>$k} 0..$#e} 0..19;my @one=(0..$both-1,$start..$start+$count-1);need(@more<=@one);map {($one[$_],$_<@more?$more[$_]:())} 0..$#one}
# The least turn of the seats that gives nobody the same paper twice and no pair in use.
sub turn {my($who,$what,$used)=@_;my $n=@$who;S:for my $s(0..$n-1){my %z;for my $i(0..$n-1){my $k=$who->[($i+$s)%$n].' '.$what->[$i];next S if $used->{$k}||$z{$k}++}return $s}undef}
sub arrange {
 my @g=groups(@_);my(@a,@b);my $paper=0;for(@g){my(undef,undef,$n,$r,$m)=@$_;for(1..$m){push @a,($paper)x$r;push @b,($paper)x($n-$r);$paper++}}need(@a==176&&@b==182);
 my @one=seats(29,29,107,8,(2)x13,(1)x6);my @two=seats(29,136,97,(3)x4,(2)x22);my $s=turn(\@one,\@a,{});return undef unless defined $s;my $t=turn(\@two,\@b,{map {$one[($_+$s)%176].' '.$a[$_]=>1} 0..175});defined $t?O(with=>I(some(@g)),shifts=>is($s,$t)):undef
}
my %editors=(fewest=>[2,sub{my @x=li($_[0],1,9,0,1e5);my $left=whole($_[1]);need($left<=weighted(@x));my $papers=0;for my $i(reverse 1..@x){my $take=min($x[$i-1],up($left,$i));$papers+=$take;$left=max(0,$left-$take*$i)}I($papers)}],
 most=>[1,sub{I(total(map {min(@$_)} table($_[0],1,20,2)))}],features=>[1,\&features],arrange=>[1,\&arrange],
 roster=>[4,sub{my $both=code($_[0],0,1000);my($start,$count)=(code($_[1],$both,1000),code($_[2],0,1000));my @e=li($_[3],0,200,0,20);need(@e<=$count);is(seats($both,$start,$count,@e))}],
 rotate=>[3,sub{my @a=li($_[0],1,400,0,1000);my @b=li($_[1],1,400,0,1000);need(@a==@b);I(turn(\@a,\@b,{map {("@$_"=>1)} table($_[2],0,1000,2,0,1000)}))}]);
my %units=(units=>[4,sub{my($x,$y,$z)=map {whole($_)} @_[0..2];my @k=li($_[3],1,9);my $r=weighted(@k);need($r>0&&$x<=$r&&$y<=$z&&$z>0);[S("$x/$r"),S("$y/$z"),R(half_up(1000*$k[0],total(@k))/10)]}]);
my %kept=(kept=>[3,sub{my($x,$y,$z)=(code($_[0],1),whole($_[1]),whole($_[2]));need($z<=$x);my @r=([$x+$y-$z,$x+$y],[$x-$z,$x]);[(map {S("$_->[0]/$_->[1]")} @r),map {R(half_up(10000*$_->[0],$_->[1])/100)} @r]}]);

sub agree {my($x,$y,$z,$w)=@_;my $n=$x+$y+$z+$w;my $by=($x+$y)*($x+$z)+($z+$w)*($y+$w);$by==$n*$n?undef:S(frac($n*($x+$w)-$by,$n*$n-$by))}
sub two {map {@$_} table($_[0],2,2,2)}
sub grades {my @r=table($_[0],0,100,2,1,9);my(%x,%y);for(@r){$x{$_->[0]}++;$y{$_->[1]}++}my $by=total(map {$x{$_}*($y{$_}//0)} keys %x);my $n=@r;ratio($n*(grep {$_->[0]==$_->[1]} @r)-$by,$n*$n-$by)}
my %sample=(sample=>[2,sub{my @r=table($_[0],1,50,2);my $all=code($_[1],0,1e8);need(all {$_->[1]<=$_->[0]} @r);my $n=total(map {$_->[0]} @r);is($n,$all,$all-$n,total(map {$_->[1]} @r))}]);
my %higher=(higher=>[1,sub{my @r=table($_[0],1,50,2,-1e6,1e6);[map {my $i=$_;S((grep {$_->[$i]>0} @r).'/'.@r)} 0,1]}]);
my %kappa=(kappa=>[1,sub{agree(two(@_))}],filled=>[2,sub{my @t=two($_[0]);my $m=code($_[1],0,20);[agree(@t),map {agree(@t[0,1],$t[2]+$_,$t[3]+$m-$_)} 0..$m]}],grades=>[1,\&grades]);

# Counts of citations as [value, papers] in order.
sub in_order {my %m=@_;my @c=map {[$_,$m{$_}]} sort {$a<=>$b} keys %m;need(total(map {$_->[1]} @c)<=10000);@c}
sub tally {my @r=map {my($x,$k)=arity($_,2);[code($x,0,1e9),code($k,1,1e4)]} sized($_[0],1,2000);uniq(map {$_->[0]} @r);in_order(map {@$_} @r)}
sub joined {my @c=map {my($i,$j,$m)=arity($_,3);$j=code($j,0,1e9);[code($i,0,$j),$j,code($m,1,1e4)]} sized($_[0],1,2000);my(%x,%y);for(@c){$x{$_->[0]}+=$_->[2];$y{$_->[1]}+=$_->[2]}(\@c,[in_order(%x)],[in_order(%y)])}
# Twice the distance of each average rank from the middle rank, and the sum of squares.
sub middle {my $n=total(map {$_->[1]} @_);my($at,$sq,%u)=(0,0);for(@_){my($x,$k)=@$_;my $z=$u{$x}=2*$at+$k-$n;$at+=$k;$sq+=$k*$z*$z}(\%u,$sq)}
# The status is -1 below, 0 inside and 1 above the numbers that print as p thousandths.
sub linked {
 my($c,$x,$y,$p)=@_;my($u,$v2)=middle(@$x);my($v,$w2)=middle(@$y);return undef unless $v2&&$w2;my $d=total(map {$_->[2]*$u->{$_->[0]}*$v->{$_->[1]}} @$c);
 my $z=Math::BigInt->new(2000)->bmul($d)->bpow(2);my $bound=sub{Math::BigInt->new($_[0])->bpow(2)->bmul($v2)->bmul($w2)};[I($d),I($d<=0||$z<$bound->(2*$p-1)?-1:$z>=$bound->(2*$p+1)?1:0),R($d/sqrt($v2*$w2))]
}
sub extreme {
 my($x,$y,$high)=@_;my @past=map {[@$_]} @$x;my(@pile,@out);
 for(@$y){my($j,$n)=@$_;push @pile,shift @past while @past&&$past[0][0]<=$j;while($n){need(scalar @pile);my $top=$pile[$high?0:-1];my $m=min($n,$top->[1]);push @out,[$top->[0],$j,$m];$n-=$m;$top->[1]-=$m;next if $top->[1];if($high){shift @pile}else{pop @pile}}}
 \@out
}
sub scores {
 my @c=tally($_[0]);my $way=text($_[1]);my $f={mid=>sub{2*$_[0]+$_[1]+1},min=>sub{$_[0]+1},max=>sub{$_[0]+$_[1]},dense=>sub{$_[2]}}->{$way};need($f);my($at,$i,$all,@v)=(0,0,0);
 for(@c){my $s=$f->($at,$_->[1],++$i);$at+=$_->[1];$all+=$_->[1]*$s;push @v,$s}[map {is($c[$_][0],$at*$v[$_]-$all)} 0..$#c]
}
sub extremes {my @x=tally($_[0]);my @y=tally($_[1]);my $p=code($_[2],1,1000);need(total(map {$_->[1]} @x)==total(map {$_->[1]} @y));my($lo,$hi)=map {linked(extreme(\@x,\@y,$_),\@x,\@y,$p)} 0,1;$lo?O(low=>$lo,high=>$hi,open=>B($lo->[1]{v}<=0&&$hi->[1]{v}>=0)):undef}
sub witness {my($c,$a,$b)=joined($_[0]);my @x=tally($_[1]);my @y=tally($_[2]);my $p=code($_[3],1,1000);my $s=sub{join ' ',map {@$_} @_};need($s->(@$a)eq$s->(@x)&&$s->(@$b)eq$s->(@y));linked($c,$a,$b,$p)}
my %ranks=(scores=>[2,\&scores],fixed=>[2,sub{my $p=code($_[1],1,1000);linked(joined($_[0]),$p)}]);
my %reached=(extremes=>[3,\&extremes],witness=>[4,\&witness]);

# The macro score is 2000*m*t/x + 2000*(n-m)*v/y in units of n/1000. Whole parts and remainders stay below 2**53.
sub fits {
 my($n,$m,$t,$b,$p,$r,$f,$w)=@_;return 0 unless $t>0&&$t<=$m&&$m<$n&&$b>=0&&$b<=$n-$m;my $x=$m+$t+$b;my $y=2*$n-$x;return 0 unless rounded($t,$t+$b,$p)&&rounded($t,$m,$r)&&rounded(2*$t,$x,$f);
 my($c,$d)=(4000*$m*$t,4000*($n-$m)*($n-$m-$b));my $whole=div($c,$x)+div($d,$y);my $rest=$c%$x*$y+$d%$y*$x;(2*$w-1)*$n<=$whole+div($rest,$x*$y)&&$whole+up($rest,$x*$y)<=(2*$w+1)*$n
}
sub found {my($n,$m,@r)=@_;map {my $t=$_;my @b=grep {fits($n,$m,$t,$_,@r)} max(0,up(2000*$t,2*$r[0]+1)-$t)..min($n-$m,div(2000*$t,2*$r[0]-1)-$t);@b?[$t,@b[0,-1],scalar @b]:()} max(1,up((2*$r[1]-1)*$m,2000))..min($m,div((2*$r[1]+1)*$m,2000))}
# The least quotient for the sign 1, the greatest for -1.
sub pick {my($sign,$best,@q)=@_;for(@q){$best=$_ if $sign*($_->[0]*$best->[1]<=>$best->[0]*$_->[1])<0}$best}
sub points {
 my $n=code($_[0],2,6e5);my $m=code($_[1],1,$n-1);my @r=map {[li($_,4,4,1,1000)]} sized($_[2],2,6);my @z=map {[found($n,$m,@$_)]} @r;return undef unless all {@$_} @z;my $last=pop @z;need(all {$last->[0][0]>$_->[-1][0]} @z);
 my $low=pick(1,map {my $h=$_;pick(-1,map {pick(1,map {[$h->[1]-$_->[2],$h->[0]-$_->[0]]} @$_)} @z)} @$last);my $high=pick(-1,map {my $h=$_;pick(-1,map {pick(-1,map {[$h->[2]-$_->[1],$h->[0]-$_->[0]]} @$_)} @z)} @$last);
 [S(frac(@$low)),S(frac(@$high)),[map {I(total(map {$_->[3]} @$_))} @z,$last]]
}
my %sentences=(matches=>[5,sub{B(fits(code($_[0],2,6e5),(map {code($_,-1e6,1e6)} @_[1..3]),li($_[4],4,4,1,1000)))}],band=>[3,sub{my $n=code($_[0],2,6e5);[map {is(@$_)} found($n,code($_[1],1,$n-1),li($_[2],4,4,1,1000))]}],points=>[3,\&points],
 gaps=>[2,sub{my @c=table($_[0],2,10,2);my($u,$v)=arity($_[1],2);($u,$v)=(code($u,0,1e4),code($v,1,1e4));my @cost=map {$v*$_->[1]-$u*$_->[0]} @c;my $last=pop @cost;ss(map {frac($_-$last,$v)} @cost)}]);

# n voters for each of the models with c yes each, of which k are needed.
sub ballot {
 my($n,$c,$k)=@_;need($n>=1);my @c=li($c,1,8,0,$n);$k=code($k,1,scalar @c);my @d=sort {$b<=>$a} @c;
 (max(0,map {up(total(@d[0..$_-1])-($k-1)*$n,$_-$k+1)} $k..@d),min($n,map {div(total(@d[$_..$#d]),$k-$_)} 0..$k-1),@c)
}
# Every model takes the seats after those of the model before it, in a circle.
sub around {
 my($out,$size,@votes)=@_;return unless $size;my $at=0;my %cut=(0=>1,$size=>1);my @arcs;for(@votes){push @arcs,[$at,$_];$at=($at+$_)%$size;$cut{$at}=1}
 my @z=sort {$a<=>$b} keys %cut;for my $i(1..$#z){$out->{join '',map {($z[$i-1]-$_->[0])%$size<$_->[1]?1:0} @arcs}+=$z[$i]-$z[$i-1]}
}
sub named {my %m=@_;O(map {$_=>I($m{$_})} sort keys %m)}
sub realize {my $n=code($_[0],1);my($lo,$hi,@c)=ballot($n,@_[1,2]);my $y=whole($_[3]);need($lo<=$y&&$y<=$hi);my %o;around(\%o,$y,map {min($_,$y)} @c);around(\%o,$n-$y,map {max(0,$_-$y)} @c);named(%o)}
sub losses {my($n,$m)=map {code($_,1)} @_[0,1];my($a,$b,@t)=ballot($m,@_[2,4]);my($c,$d,@f)=ballot($n-$m,@_[3,4]);need(@t==@f);[map {my($t,$f)=@$_;[I($t),I($f),S(frac($m-$t+2*$f,2))]} [$b,$c],[$a,$d]]}
# Counts by the number that a word of j digits stands for.
sub votes {my($j,$t)=@_;my $m=obj($t);my @v=(0)x2**$j;for(keys %$m){need(/\A[01]{$j}\z/);$v[oct "0b$_"]=whole($m->{$_})}@v}
sub ones {sprintf('%b',$_[0])=~tr/1//}
sub by_votes {my($j,@v)=@_;my @h=(0)x($j+1);$h[ones($_)]+=$v[$_] for 0..$#v;@h}
sub word {my($i,$j)=@_;$j?sprintf("%0${j}b",$i):''}
my %ballots=(bounds=>[3,sub{is((ballot(code($_[0],1),@_[1,2]))[0,1])}],realize=>[4,\&realize],losses=>[5,\&losses],
 switch=>[4,sub{my $j=code($_[0],1,6);my $k=code($_[3],1,$j);my($p,$q)=map {(by_votes($j,votes($j,$_)))[$k-1]} @_[1,2];S(frac(2*$q-$p,2))}]);

sub project {my $j=code($_[0],1,6);my @v=votes($j,$_[1]);my @at=li($_[2],0,6,0,$j-1);uniq(@at);my %o=map {word($_,scalar @at)=>0} 0..2**@at-1;for(0..$#v){my @w=split //,word($_,$j);$o{join '',@w[@at]}+=$v[$_]}named(%o)}
sub inspect {
 my $j=code($_[0],1,6);my @v=votes($j,$_[1]);my @h=by_votes($j,@v);my @s=(0)x($j+1);for my $r(0..$j){my $c=1;for(0..$r){$s[$_]+=$c*$h[$r];$c=$c*($r-$_)/($_+1)}}
 my @low=map {my $odd=$_;min(@v[grep {($j-ones($_))%2==$odd} 0..$#v])} 0,1;O(hist=>is(@h),S=>is(@s),u_range=>is($s[$j]-$low[0],$s[$j]+$low[1]))
}
# Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
sub proper {my $j=code($_[0],1,6);my @x=votes($j,$_[1]);my @y=votes($j,$_[2]);my $u=$y[-1]-$x[-1];[B(all {$y[$_]-$x[$_]==(($j-ones($_))%2?-$u:$u)} 0..$#x),I($u)]}
sub decision {my $j=code($_[0],1,6);my @x=votes($j,$_[1]);my @y=votes($j,$_[2]);my $k=code($_[3],1,$j);my($t,$f)=map {whole($_)} @_[4,5];need($t<=total(@x)&&$f<=total(@y));my($p,$q)=map {total((by_votes($j,@$_))[$k..$j])} \@x,\@y;S(frac($t-$p+2*($q-$f),2))}
my %joint=(project=>[3,\&project],inspect=>[2,\&inspect],proper=>[3,\&proper],decision=>[6,\&decision]);

my %group=('FC-Q'=>\%order,'FC-P'=>\%pooled,'FC-W'=>\%worlds,'CR-U'=>\%contrast,'CR-S'=>\%floor,'CR-M'=>\%move,'PV-B'=>{without=>[1,\&without]},'PV-C'=>\%pairs,'EC-U'=>\%units,'EC-C'=>\%kept,'EC-M'=>\%editors,
 'AM-N'=>\%sample,'AM-R'=>\%higher,'AM-K'=>\%kappa,'R-F'=>\%ranks,'R-P'=>\%reached,'V-L'=>\%sentences,'V-K'=>\%ballots,'V-J'=>\%joint);
run(map {my $ops=$group{$_};($_=>sub{my($k,$p)=arity(shift,2);my $f=$ops->{str($k)};need($f);$f->[1]->(arity($p,$f->[0]))})} keys %group);
