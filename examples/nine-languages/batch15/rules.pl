use strict;use warnings FATAL=>'all';use Kit;use Args;use List::Util qw(min);
sub said {my $v=maybe($_[0],\&bit);defined $v?B($v):undef}
run(
'F10.claim'=>sub{my($d,$o,$t,$r,$g)=arity(shift,5);my @d=map {str($_)} lst($d);my %o=map {str($_)=>1} lst($o);need(@d&&%o);my $ordered;if(!isnull($t)){my($p,$q)=map {number($_)} arity($t,2);$ordered=B($p<$q)}
 my @c=(B(!grep {$o{$_}} @d),$ordered,said($r),said($g));my $ready=(grep {defined&&!$_->{v}} @c)?B(0):(grep {!defined} @c)?undef:B(1);O(separate=>$c[0],ordered=>$c[1],rivals=>$c[2],origin=>$c[3],ready=>$ready)},
'F10.hiring'=>sub{my($p,$q,$r,$s)=arity(shift,4);my($m,$o,$j)=map {whole($_)} $p,$q,$r;my $closed=bit($s);my $n=$closed?$m:$m+$o;my $chance=$n?min($j,$n)/$n:0;O(members=>$m?R($chance):undef,outsiders=>!$o?undef:$closed?R(0):R($chance))},
'F10.loan'=>sub{my($t,$c,$g)=arity(shift,3);my @r=map {[bit($_->[1]),bit($_->[2])]} keyed($t,3);my($complete,$received)=(bit($c),bit($g));my $able=grep {$_->[0]&&$_->[1]} @r;need($able||!$received||!$complete);
 O(willing=>I(scalar grep {$_->[0]} @r),feasible=>$able||$received?B(1):$complete?B(0):undef,received=>B($received))},
'F10.motives'=>sub{my($w,@f)=arity(shift,4);my $who=maybe($w,\&str);need(!defined $who||$who=~/\A(?:nobody|recipient|community)\z/);my($g,$b,$s)=map {maybe($_,\&bit)//-1} @f;my $is=sub{!defined $who||$who eq $_[0]};my $plain=$is->('recipient')&&$g!=1;
 my @z=(['bounded solidarity',$is->('nobody')&&$b!=0],['enforceable trust',$is->('community')||$is->('recipient')&&$g!=0],['market exchange',$plain&&$s!=0],['reciprocity',$plain&&$s!=1],['value introjection',$is->('nobody')&&$b!=1]);[map {S($_->[0])} grep {$_->[1]} @z]},
);
