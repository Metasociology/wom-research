use strict;use warnings FATAL=>'all';use Kit;use Args;use List::Util qw(min);
sub amount {number($_[0],0)}
# Amounts are compared as written, so .1 and .7 together reach .8.
sub over {my $limit=shift;exact($limit,-1,map {($_,1)} @_)}
run(
'F06.sanction'=>sub{my($t,$q,$l)=arity(shift,3);my @r=keyed($t,3);my @who=heads(@r);my %hurt=map {$_=>1} grep {bit($r[$_][1])} 0..$#r;my $enough;
 if(islist($q)){my @need=names($q);need(@need);my @held=map {my %h=map {str($_)=>1} lst($_->[2]);\%h} @r;$enough=sub{my @g=@_;!grep {my $task=$_;!grep {$held[$_]{$task}} @g} @need}}
 else{my $limit=amount($q);need($limit>0);my @held=map {amount($_->[2])} @r;$enough=sub{over($limit,@held[@_])>=0}}
 my @harmed=sort {$a<=>$b} keys %hurt;my @alone=by_text(map {$who[$_]} grep {$enough->($_)} @harmed);my $joint=B(0);
 if(isnull($l)){$joint=undef if @harmed>1&&$enough->(@harmed)}else{$joint=B(1) if grep {@$_>1&&$enough->(@$_)} components(graph(\@who,[rows($l,2)]),\%hurt)}
 O(externality=>B(scalar @harmed),alone=>[map {S($_)} @alone],joint=>$joint,possible=>@alone?B(1):$joint)},
'F06.credit'=>sub{my($t)=arity(shift,1);my @r=map {[amount($_->[1]),maybe($_->[2],\&share)]} keyed($t,3);my $at=sub{my $u=shift;R(summed(map {$_->[0]*($_->[1]//$u)} @r))};O(outstanding=>R(summed(map {$_->[0]} @r)),callable=>[$at->(0),$at->(1)])},
'F06.family'=>sub{my($x,$y,$z)=arity(shift,3);my($p,$q,$r)=(amount($x),amount($y),share($z));need($p<=$q);O(product=>R(($q-$p)*$r),minimum=>R(min($q,$r)-min($p,$r)),additive=>R($q-$p))},
'F06.invest'=>sub{my($c,$o,$l)=arity(shift,3);my($cost,$own)=(amount($c),amount($o));my @others=map {amount($_)} lst($l);my $alone=$own>$cost;my $both=over($cost,$own,@others)>0;O(alone=>B($alone),together=>B($both),underinvestment=>B($both&&!$alone))},
);
