composition <- function(x) { r <- keyed(arity_(x,1)[[1]],4); compare(strs(r,3),1-nums(r,2,bit_),nums(r,4,bit_)) }
rules <- list(C11.composition=composition)
rule <- function(id,x) rules[[substring(id,3)]](x)
