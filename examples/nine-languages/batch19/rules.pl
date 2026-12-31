use strict;use warnings FATAL=>'all';use Kit;use Args;use List::Util qw(sum0);
my %CLOSE=(friends=>1,family=>.75,acquaintances=>.5,strangers=>0,dislike=>0);
# Table 2, printed page 370. Opportunity, preference, ability, and coefficients printed without an asterisk.
my %TABLE=(known=>['black-,hispanic-','extroversion+','',''],discuss=>['black-,female-,hispanic-','extroversion+','',''],density=>['asian-','extroversion+','quality+','openness-'],sex=>['age squared+,female-','','',''],
 race=>['asian+,black+,hispanic+,native-,other+','openness+','accuracy+',''],age=>['asian-','extroversion-','','']);
sub joint {my($x,$f,@names)=@_;my($t)=arity($x,1);my @r=map {[(map {bit($_)} @$_[1..3]),$f->($_->[4])]} keyed($t,5);my $from=@r?$r[0][3]:0;$_->[3]-=$from for @r;jointly(\@r,@names)}
run(
'R03.available'=>sub{my($t,$o,$m)=arity(shift,3);my @r=keyed($t,2);my @who=heads(@r);my @size=map {whole($_->[1])} @r;my $own=at_name(\@who,$o);my $all=sum0(@size);need($size[$own]>=1&&$all>1);
 my @left=@size;$left[$own]--;my @met=map {at_name(\@who,$_)} lst($m);need(--$left[$_]>=0) for @met;my $seen=mean(map {$_==$own?0:1} @met);my $expected=($all-$size[$own])/($all-1);O(observed=>R($seen),expected=>R($expected),excess=>R(minus($seen,$expected)))},
'R03.density'=>sub{my($t)=arity(shift,1);my @p=map {maybe($_,sub{my $w=str(shift);need(exists $CLOSE{$w});$CLOSE{$w}})} lst($t);my @known=grep {defined} @p;O(density=>R(mean(@known)),missing=>I(@p-@known),ifZero=>@p?R(sum0(@known)/@p):undef)},
# Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
'R03.order'=>sub{my($t)=arity(shift,1);my @r=map {[bit($_->[1]),bit($_->[2]),number($_->[3])]} keyed($t,4);my $gap=sub{my $f=shift;minus(map {my $k=$_;mean(map {$_->[2]-$r[0][2]} grep {$_->[0]==$k&&$_->[1]==$f} @r)} 1,0)};
 my($before,$after)=map {scalar $gap->($_)} 1,0;O(before=>R($before),after=>R($after),interaction=>R(minus($after,$before)))},
'R03.related'=>sub{my($o)=arity(shift,1);my $k=str($o);need(exists $TABLE{$k});my @g=map {[map {[S(substr $_,0,-1),I(/\+\z/?1:-1)]} split /,/]} @{$TABLE{$k}};O(opportunity=>$g[0],preference=>$g[1],ability=>$g[2],unmarked=>$g[3])},
'R03.together'=>sub{joint(shift,\&number,qw(opportunity preference ability))},'R05.explain'=>sub{joint(shift,\&bit,qw(strength parentChild woman))},
'R05.supply'=>sub{my($t)=arity(shift,1);my @r=map {[str($_->[0]),whole($_->[1]),share($_->[2])]} keyed($t,3);need(@r);my @s=map {$_->[1]*$_->[2]} @r;
 my @top=grep {my $v=$_;!grep {$_->[2]>$v->[2]} @r} @r;my @most=grep {my $v=$_;!grep {exact(@$_[1,2],-$v->[1],$v->[2])>0} @r} @r;O(supply=>[map {[S($r[$_][0]),R($s[$_])]} 0..$#r],total=>R(summed(@s)),likeliest=>[map {S($_)} by_text(map {$_->[0]} @top)],largest=>[map {S($_)} by_text(map {$_->[0]} @most)])},
);
