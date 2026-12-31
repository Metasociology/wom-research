use strict;use warnings FATAL=>'all';use Kit;use Args;use List::Util qw(max sum0);
sub amount {number($_[0],0)}
run(
'F17.membership'=>sub{my($s,$l,$j)=arity(shift,3);my @path=(amount($s));my $stay=1-share($l);push @path,$path[-1]*$stay+amount($_) for lst($j);my $top=max(@path);my($peak)=grep {$path[$_]>=$top-1e-9} 0..$#path;O(path=>[map {R($_)} @path],peak=>I($peak))},
'F17.reciprocity'=>sub{my($t,$p)=arity(shift,2);my $me=str($p);my @e=map {[str($_->[0]),str($_->[1]),maybe($_->[2],\&str)//'']} my @r=rows($t,3);need(!grep {$_->[0] eq $_->[1]} @e);need(!grep {!isnull($_->[2])&&$_->[2]{v}!~/\A(?:receiver|anyone)\z/} @r);
 my %n=map {$_=>[0,0,0]} 'receiver','anyone','';my %later;for(reverse @e){$later{$_->[0]}=1 if $_->[1] eq $me;$n{$_->[2]}[$later{$_->[1]}?0:%later?1:2]++ if $_->[0] eq $me}
 my @z=map {[map {I($_)} @$_]} @n{'receiver','anyone',''};O(specific=>$z[0],generalized=>$z[1],unknown=>$z[2])},
'F17.spillover'=>sub{my($t,$o,$s)=arity(shift,3);my @r=map {[str($_->[0]),maybe($_->[1],\&str)//'',whole($_->[2])]} keyed($t,3);my($own,$shared)=(amount($o),number($s));my $lost=$shared!=0&&grep {$_->[1] eq ''&&$_->[2]} @r;my %total;$total{$_->[1]}+=$_->[2] for @r;
 [map {[S($_->[0]),$lost||$shared!=0&&$_->[1] eq ''?undef:R(exact($own,$_->[2],$shared,$total{$_->[1]}-$_->[2]))]} @r]},
'F20.accumulate'=>sub{my($t,$k,$q,$w,$n)=arity(shift,5);my @r=keyed($t,3);need(@r==2);my $keep=share($k);my $rate=number($q,0,10);my $kind=str($w);need($kind=~/\A(?:proportional|equal)\z/);my $periods=count($n,50);
 my @paths=map {my @p=(amount($_->[1]));my $labour=number($_->[2],0,10);need($p[0]>0);push @p,$keep*$p[-1]+$rate*$labour*($kind eq 'equal'?1:$p[-1]) for 1..$periods;\@p} @r;my @ends=map {[$paths[0][$_],$paths[1][$_]]} 0,-1;
 O(paths=>[map {[map {R($_)} @$_]} @paths],gap=>[map {R($_->[0]-$_->[1])} @ends],ratio=>[map {$_->[1]?R($_->[0]/$_->[1]):undef} @ends])},
'F20.network'=>sub{my($t,$n,$l)=arity(shift,3);my($now,$lasts)=(number($n),amount($l));my(@ready,@unknown,@amounts);
 for(keyed($t,5)){my $last=maybe($_->[3],\&number);need(!defined $last||$last<=$now);my $m=amount($_->[4]);
  # As written, 10.3 less 10 is .3. In floats it is a little more.
  my @c=((map {maybe($_,\&bit)} @$_[1,2]),defined $last?(exact($now,1,$last,-1,$lasts,-1)<=0?1:0):undef);next if grep {defined&&!$_} @c;if(grep {!defined} @c){push @unknown,str($_->[0])}else{push @ready,str($_->[0]);push @amounts,$m}}
 O(ready=>[map {S($_)} by_text(@ready)],unknown=>[map {S($_)} by_text(@unknown)],amounts=>[map {R($_)} sort {$a<=>$b} @amounts])},
);
