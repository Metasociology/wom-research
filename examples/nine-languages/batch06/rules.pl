use strict;use warnings FATAL=>'all';use Kit;use Args;
# Table 5, thousandths of log odds and standard errors.
my @FORMS=qw(bonding bridging);my @MODELS=('alone','together','own ties','race');my @GROUPS=qw(Black Asian Native Other);
my @MAIN=([[-127,32],[-151,35],[-101,36],[-196,39]],[[21,41],[-53,39],[-43,39],[-70,43]]);
my @MORE=([[296,107],[-190,224],[-20,216],[248,101]],[[153,96],[-179,226],[-44,241],[-35,110]]);
run(
'C10.association'=>sub{my($f,$m)=arity(shift,2);my($e,$s)=@{$MAIN[at_name(\@FORMS,$f)][at_name(\@MODELS,$m)]};my($lo,$hi)=(100*$e-196*$s,100*$e+196*$s);my($p,$l,$h)=($e/1e3,$lo/1e5,$hi/1e5);
 O(logOdds=>R($p),interval=>[R($l),R($h)],oddsRatio=>R(exp $p),oddsInterval=>[R(exp $l),R(exp $h)],differs=>B($lo>0||$hi<0))},
'C10.race'=>sub{my($f,$g)=arity(shift,2);my $i=at_name(\@FORMS,$f);my($e,$s)=@{$MORE[$i][at_name(\@GROUPS,$g)]};my $p=($MAIN[$i][3][0]+$e)/1e3;O(logOdds=>R($p),oddsRatio=>R(exp $p),interaction=>[R($e/1e3),R($s/1e3)])},
'C10.levels'=>sub{my($r)=arity(shift,1);jointly([map {[map {bit($_)} @$_[1..3]]} keyed($r,4)],'community','own')},
);
