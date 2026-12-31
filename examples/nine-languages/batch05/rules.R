moves <- function(x) {
 arity_(x,2); age <- x[[2]]; if(!is.null(age)) str_(age); r <- rows(x[[1]],4); a <- heads(r); b <- strs(r,2); g <- strs(r,3); n <- nums(r,4,whole); need(is.null(age)||any(g==age))
 use <- a!=b&(is.null(age)|(if(is.null(age)) TRUE else g==age))
 lapply(sorted(unique(c(a,b))),function(p) { i <- sum(n[use&b==p]); o <- sum(n[use&a==p]); list(p,int(i),int(o),int(i-o)) })
}
position <- function(x) {
 r <- keyed(arity_(x,1)[[1]],4); need(length(r)>0); who <- heads(r); n <- lapply(2:4,function(k) nums(r,k,whole)); lead <- lapply(n,function(v) as.list(sorted(who[v==max(v)])))
 list(residents=lead[[1]],arrivals=lead[[2]],departures=lead[[3]],net=lapply(seq_along(who),function(i) list(who[i],int(n[[2]][i]-n[[3]][i]))))
}
composition <- function(x) { r <- keyed(arity_(x,1)[[1]],4); compare(strs(r,3),1-nums(r,2,bit_),nums(r,4,bit_)) }
pathway <- function(x) {
 v <- vapply(arity_(x,3),function(r) as.numeric(number(r,-1,1)),0); a <- v[1]; c1 <- v[2]; b <- v[3]; need(abs(a)<1&&fits(a,b,c1))
 rest <- exact(1,1,a,-a); second <- exact(b,1,a,-c1)/rest; list(direct=exact(c1,1,a,-b)/rest,second=second,through=a*second)
}
# Whether 1+2abc-a*a-b*b-c*c+1e-12 is nought or more, from every digit of the numbers as written. Near one a float would lose them.
fits <- function(a,b,c1) {
 z <- numeric(1100)                       # the digit of 1e-1000 comes first
 for(t in list(c(1,1,1,1),c(2,a,b,c1),c(-1,a,a,1),c(-1,b,b,1),c(-1,c1,c1,1),c(1,1e-12,1,1))) if(all(t!=0)) {
  d <- t[1]*prod(sign(t[-1])); last <- 1000
  for(x in t[-1]) { f <- written(x); last <- last+f$p; e <- numeric(length(d)+length(f$d)-1); for(j in seq_along(f$d)) { k <- seq_along(d)+j-1; e[k] <- e[k]+d*f$d[j] }; d <- e }
  k <- last+seq_along(d); z[k] <- z[k]+d
 }
 for(k in 1:1099) { z[k+1] <- z[k+1]+z[k]%/%10; z[k] <- z[k]%%10 }
 z[1100]>=0
}
rules <- list(C07.moves=moves,C07.position=position,C09.composition=composition,C09.pathway=pathway)
rule <- function(id,x) rules[[substring(id,3)]](x)
