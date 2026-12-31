use strict;use warnings FATAL=>'all';use Kit;use Args;
sub job {my($r)=@_;my $c=str($r->[1]);need($c=~/\A(?:actor|writer|director)\z/);$c.' '.str($r->[0])}
run(
'C01.curve'=>sub{my($p,$q,$o)=arity(shift,3);my($l,$c)=(number($p),number($q));my @r=rows($o,3);need(@r>0);uniq(map {whole($_->[1]).' '.str($_->[0])} @r);my @v=map {share($_->[2])} @r;
 my($lo,$hi)=(sort {$a<=>$b} @v)[0,-1];my $t=$c==0?undef:-$l/(2*$c);my @past=map {str($r[$_][0])} grep {defined $t&&$v[$_]>$t} 0..$#v;my %p=map {$_=>1} @past;
 O(turn=>R($t),inside=>B(defined $t&&$lo<$t&&$t<$hi),beyond=>[I(scalar keys %p),I(scalar @past)],slopes=>[map {R($l+2*$c*$_)} ($lo,$hi)])},
'C01.stages'=>sub{my($s)=arity(shift,1);my %k=('2007-2011'=>[2.58,1.96,-1.64,1.11],'2012-2017'=>[2.15,1.22,-2.54,1.38]);my $k=$k{text($s)};need($k);
 O(linear=>[map {R($_)} @$k[0,1]],squared=>[map {R($_)} @$k[2,3]],turn=>R(-$k->[0]/(2*$k->[2])))},
'C02.record'=>sub{my($e,$t,$h,$y)=arity(shift,4);my $ego=str($e);my $year=number($y);my $team=uniq(map {job($_)} rows($t,2));need($team->{"actor $ego"});
 my %early;for(rows($h,3)){my $k=job($_);$early{$k}=1 if number($_->[2])<$year}
 my %n=(actor=>0,writer=>0,director=>0);for(grep {$early{$_}} keys %$team){my($c,$p)=split / /,$_,2;$n{$c}++ if $p ne $ego}
 O(actors=>I($n{actor}),writers=>I($n{writer}),director=>B($n{director}>0))},
'C02.mediated'=>sub{my($r)=arity(shift,1);compare(map {my($e,$s,$y)=map {bit($_)} @$_[1..3];[$s,1-$e,$y]} keyed($r,4))},
'C02.within'=>sub{my($r)=arity(shift,1);compare(map {[str($_->[0]),1-bit($_->[1]),bit($_->[2])]} rows($r,3))},
'C02.chances'=>sub{my($x,$y,$z)=arity(shift,3);my($p,$m,$n)=(number($x,1e-9,1-1e-9),number($y,-20,20),number($z,-20,20));my($u,$v,$w)=map {1/(1+(1-$p)/$p*exp(-$_))} ($m,$n,$m+$n);
 O(own=>R($u),team=>R($v),both=>R($w),excess=>R($w-$u-$v+$p))},
);
