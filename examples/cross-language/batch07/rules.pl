use strict;use warnings FATAL=>'all';use Kit;use Args;
run('C11.composition'=>sub{my($r)=arity(shift,1);compare(map {[str($_->[2]),1-bit($_->[1]),bit($_->[3])]} keyed($r,4))});
