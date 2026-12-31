# Three comparison programs as functions of their inputs. A request is [operation, parameters].
use strict;use warnings FATAL=>'all';use Kit;use Args;
use constant TOP=>9007199254740991;
my @ROLES=qw(coordinator representative itinerant gatekeeper liaison unknown);
sub group {maybe($_[0],\&str)}
sub role {
 my($x,$y,$z)=@_;return 'unknown' if grep {!defined} $x,$y,$z;
 return $y eq $z?'coordinator':'representative' if $x eq $y;
 $x eq $z?'itinerant':$y eq $z?'gatekeeper':'liaison';
}
sub tally {
 my @v=lst($_[0]);need(@v<=8);my @g=map {scalar group($_)} @v;uniq(map {defined $_?"=$_":''} @g);my %n=map {$_=>0} @ROLES;
 for my $x(@g){for my $y(@g){$n{role($x,$y,$_)}++ for @g}}
 O(map {$_=>I($n{$_})} @ROLES);
}
sub pairs {
 my($n,$area,$job,$both)=(0)x4;
 for(rows($_[0],2)){my($p,$q)=map {[map {str($_)} arity($_,2)]} @$_;my $near=$p->[0] eq $q->[0];my $apart=$p->[1] ne $q->[1];$n++;$area++ if $near;$job++ if $apart;$both++ if $near&&$apart}
 O(same_area=>ratio($area,$n),different_job=>ratio($job,$n),both=>ratio($both,$n));
}
sub matrix {
 my($m,$who)=@_;my $n=len($m);need($n>=1&&$n<=30);$who=count($who,$n-1);my @m=map {[map {bit($_)} @$_]} rows($m,$n);
 need(!$m[$_][$_]) for 0..$n-1;O(in=>I(total(map {$_->[$who]} @m)),out=>I(total(@{$m[$who]})));
}
sub choices {
 my($names,$ties,$who)=@_;my @n=names($names);my $g=graph(\@n,[rows($ties,2)],1);my $k=at_name(\@n,$who);
 O(in=>I(scalar grep {$_->{$k}} @$g),out=>I(scalar keys %{$g->[$k]}));
}
sub claims {
 my(%seen,%n);
 for(rows($_[0],3)){my($place,$claim)=(str($_->[0]),str($_->[1]));my $v=count($_->[2],TOP);need(!$seen{$claim}{$place}++);push @{$n{$claim}},$v}
 my @out;for my $c(by_text(keys %n)){my($lo,$hi)=(sort {$a<=>$b} @{$n{$c}})[0,-1];push @out,[S($c),I($hi-$lo)] if $hi>$lo}
 \@out;
}
# The person whose friends are counted belongs to the group but not to the friends.
sub scene {
 my($m,$h,$f,$g)=map {count($_,TOP)} @_;need($g<=$h&&$g<=$f&&$f-$g<=$m-$h-1);my $p=$f?$g/$f:undef;my $e=$h/$m;
 (p=>R($p),e=>R($e),twice_p=>R(defined $p?2*$p:undef),bias=>R(defined $p&&$h?1-$p/$e:undef));
}
sub table {my %r=map {(str($_->[0])=>$_)} keyed($_[0],5);[map {my($k,@v)=@{$r{$_}};O(scenario=>S($_),scene(@v))} by_text(keys %r)]}
# The rule gets the invitation and attendance on the first day and gives attendance on the second.
sub world {
 my $y=shift;my($no,$yes)=map {my $z=$_;($y->(0,$z)+$y->(1,$z))/2} 0,1;
 O(observed_AB=>[map {[I($_),R($y->($_,$_))]} 0,1],B_rate_if_A_0=>R($no),B_rate_if_A_1=>R($yes),difference=>R($yes-$no));
}
sub rates {my @t=map {[map {share($_)} arity($_,2)]} arity($_[0],2);world(sub{$t[$_[0]][$_[1]]})}
my %story=(common_cause=>sub{$_[0]},influence=>sub{$_[1]});
sub story {my $f=$story{str($_[0])};need($f);world($f)}

my %op=(compare=>{role=>[1,sub{S(role(map {scalar group($_)} arity($_[0],3)))}],tally=>[1,\&tally],pairs=>[1,\&pairs],matrix=>[2,\&matrix],choices=>[3,\&choices],claims=>[1,\&claims]},
 exposure=>{measures=>[4,sub{O(scene(@_))}],table=>[1,\&table]},twins=>{story=>[1,\&story],world=>[1,\&rates]});
run(map {my $ops=$op{$_};($_=>sub{my($k,$p)=arity(shift,2);my $f=$ops->{str($k)};need($f);$f->[1]->(arity($p,$f->[0]))})} keys %op);
