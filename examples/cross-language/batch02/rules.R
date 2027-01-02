curve <- function(x) {
 arity_(x,3); b <- number(x[[1]]); q <- number(x[[2]]); r <- rows(x[[3]],3); need(length(r)>0); id <- heads(r); yr <- nums(r,2,whole); v <- nums(r,3,share); need(!anyDuplicated(data.frame(id,yr)))
 turn <- if(q==0) NULL else -b/(2*q); past <- if(q==0) character() else id[v>turn]; e <- range(v)
 list(turn=turn,inside=!is.null(turn)&&e[1]<turn&&turn<e[2],beyond=ints(c(length(unique(past)),length(past))),slopes=as.list(b+2*q*e))
}
stages <- function(x) {
 arity_(x,1); s <- str_(x[[1]]); k <- if(s=="2007-2011") c(2.58,1.96,-1.64,1.11) else if(s=="2012-2017") c(2.15,1.22,-2.54,1.38) else reject()
 list(linear=as.list(k[1:2]),squared=as.list(k[3:4]),turn=-k[1]/(2*k[3]))
}
CRAFTS <- c("actor","writer","director")
record <- function(x) {
 arity_(x,4); ego <- str_(x[[1]]); year <- number(x[[4]]); t <- rows(x[[2]],2); h <- rows(x[[3]],3); p <- heads(t); k <- strs(t,2); hp <- heads(h); hk <- strs(h,2); hy <- nums(h,3,number)
 need(all(c(k,hk)%in%CRAFTS)&&!anyDuplicated(data.frame(p,k))&&any(p==ego&k=="actor"))
 hit <- vapply(seq_along(p),function(i) p[i]!=ego&&any(hp==p[i]&hk==k[i]&hy<year),NA); n <- function(c1) sum(k[hit]==c1)
 list(actors=int(n("actor")),writers=int(n("writer")),director=n("director")>0)
}
mediated <- function(x) { r <- keyed(arity_(x,1)[[1]],4); compare(nums(r,3,bit_),1-nums(r,2,bit_),nums(r,4,bit_)) }
within_ <- function(x) { r <- rows(arity_(x,1)[[1]],3); compare(heads(r),1-nums(r,2,bit_),nums(r,3,bit_)) }
chances <- function(x) {
 arity_(x,3); p <- number(x[[1]],1e-9,1-1e-9); a <- number(x[[2]],-20,20); b <- number(x[[3]],-20,20); f <- function(t) 1/(1+(1-p)/p*exp(-t)); u <- f(a); v <- f(b); w <- f(a+b)
 list(own=u,team=v,both=w,excess=w-u-v+p)
}
rules <- list(C01.curve=curve,C01.stages=stages,C02.record=record,C02.mediated=mediated,C02.within=within_,C02.chances=chances)
rule <- function(id,x) rules[[substring(id,3)]](x)
