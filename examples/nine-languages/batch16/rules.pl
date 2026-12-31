use strict;use warnings FATAL=>'all';use Kit;use Args;use List::Util qw(min max);
# Figure 1, printed page 473. A minus sign marks an arrow printed as negative.
my %ARROWS=(origin=>['network'],extensity=>['network'],education=>[qw(network contact attained)],network=>[qw(-tie contact attained)],tie=>['-contact'],contact=>['attained'],attained=>[]);
sub follow {my($path,$here,$end,$sign)=@_;return [$path,$sign] if $here eq $end;map {my $minus=/^-/;(my $to=$_)=~s/^-//;follow("$path>$to",$to,$end,$minus?-$sign:$sign)} @{$ARROWS{$here}}}
run(
'F11.access'=>sub{my($t,$u)=arity(shift,2);my @r=keyed($t,2);my @v=map {number($_->[1],0)} @r;my $used=isnull($u)?undef:R($v[at_name([heads(@r)],$u)]);O(highest=>@v?R(max @v):undef,count=>I(scalar @v),range=>@v?R(max(@v)-min(@v)):undef,used=>$used)},
'F11.routes'=>sub{my($p,$q)=map {str($_)} arity(shift,2);need(exists $ARROWS{$p}&&exists $ARROWS{$q}&&$p ne $q);[map {[S($_->[0]),I($_->[1])]} sort {$a->[0] cmp $b->[0]} follow($p,$p,$q,1)]},
# Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
'F11.propositions'=>sub{my($t)=arity(shift,1);my @r=map {[bit($_->[1]),maybe($_->[2],\&bit),maybe($_->[3],\&bit),number($_->[4],0)]} keyed($t,5);need(!grep {defined $_->[1]!=defined $_->[2]} @r);
 my $from=@r?$r[0][3]:0;$_->[3]-=$from for @r;my @users=grep {defined $_->[2]} @r;my $of=sub{my $o=shift;mean(map {$_->[2]} grep {$_->[0]==$o} @users)};
 O(resources=>compare(map {[$_->[0],1-$_->[2],$_->[3]]} @users),tie=>compare(map {[$_->[0],1-$_->[1],$_->[2]]} @users),position=>R(minus($of->(1),$of->(0))),informal=>R(minus(mean(map {$_->[3]} @users),mean(map {$_->[3]} grep {!defined $_->[2]} @r))))},
'F12.process'=>sub{my($p,$q,$m,$g)=arity(shift,4);my @v=map {bit($_)} $p,$q,$m;my $r=maybe($g,\&bit);need($v[1]<=$v[0]&&$v[2]<=$v[1]&&($r//0)<=$v[2]);O(capital=>B($v[2]),processed=>I($v[1]+$v[2]),returned=>defined $r?B($r):undef)},
);
