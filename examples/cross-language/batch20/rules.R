part <- function(a,b) if(b!=0) a/b
kin <- function(x) {
 s <- as.character(unlist(lapply(keyed(arity_(x,1)[[1]],2),function(v) if(is.null(v[[2]])) "" else str_(v[[2]])))); k <- c("none","not asked","refused","helped",""); need(all(s%in%k)); n <- tabulate(match(s,k),5)
 list(none=int(n[1]),notAsked=int(n[2]),refused=int(n[3]),helped=int(n[4]),unknown=int(n[5]),helpedIfAsked=part(n[4],n[3]+n[4]))
}
disposable <- function(x) {
 arity_(x,8); b <- vapply(1:5,function(i) if(is.null(x[[i]])) NA else bit_(x[[i]])==1,NA); start <- as.numeric(number(x[[6]])); seen <- as.numeric(number(x[[8]])); end <- if(is.null(x[[7]])) NA else as.numeric(number(x[[7]])); need(start<=seen&&(is.na(end)||start<=end&&end<=seen))
 state <- function(v) if(!is.na(v)) v; four <- b[2:5]; list(candidate=state(all(b[1:4])),days=(if(is.na(end)) seen else end)-start,ended=!is.na(end),apart=state(any(four)&!all(four)))
}
baselines <- function(x) {
 arity_(x,2); r <- keyed(x[[1]],3); c_ <- strs(r,2); u <- strs(r,3); g <- graph(heads(r),rows(x[[2]],2)); n <- length(r); low <- if(n) lower.tri(diag(n)) else FALSE[0]; same <- if(n) outer(c_,c_,"==") else FALSE[0]; unit <- if(n) outer(u,u,"==") else FALSE[0]; if(!n) g <- FALSE[0]
 report <- function(p) { seen <- part(sum(same&p&g),sum(p&g)); chance <- part(sum(same&p),sum(p)); list(observed=seen,expected=chance,excess=minus(seen,chance)) }
 list(whole=report(low),within=report(low&unit),crossing=int(sum(low&g&!unit)))
}
consolidation <- function(x) { r <- rows(arity_(x,1)[[1]],3); compare(nums(r,2,bit_),1-nums(r,1,bit_),nums(r,3,bit_)) }
turnover <- function(x) { r <- rows(arity_(x,1)[[1]],2); s <- nums(r,1,bit_); e <- nums(r,2,bit_); list(formed=mean_(s),remaining=mean_(s[e==0]),endedSame=mean_(e[s==1]),endedDifferent=mean_(e[s==0])) }
formation <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],2); high <- nums(r,2,bit_); who <- heads(r); a <- graph(who,rows(x[[2]],2),TRUE); b <- graph(who,rows(x[[3]],2),TRUE)
 level <- function(h) { if(!length(r)) return(list(formed=NULL,kept=NULL)); p <- matrix(high==h,length(r),length(r)); diag(p) <- FALSE; list(formed=part(sum(p&!a&b),sum(p&!a)),kept=part(sum(p&a&b),sum(p&a))) }; list(high=level(1),low=level(0))
}
synthesis <- function(x) {
 arity_(x,3); trait <- str_(x[[2]]); measure <- str_(x[[3]]); f <- rows(x[[1]],5); k <- lapply(1:5,function(i) strs(f,i)); need(all(k[[5]]%in%c("+","-","ns"))); code <- if(length(f)) do.call(paste,lapply(k[1:4],function(v) match(v,v))) else character(); need(!anyDuplicated(code))
 m <- k[[3]]==trait&k[[4]]==measure; z <- k[[5]][m]; plus <- sum(z=="+"); less <- sum(z=="-"); ns <- sum(z=="ns")
 list(studies=int(length(unique(k[[1]][m]))),positive=int(plus),negative=int(less),ns=int(ns),reading=if(!any(m)) "not assessed" else if(plus&&less) "conflicting" else if(ns==sum(m)) "not significant" else if(ns) "mixed" else if(plus) "positive" else "negative")
}
rules <- list(R07.kin=kin,R07.disposable=disposable,R08.baselines=baselines,R08.consolidation=consolidation,R08.turnover=turnover,R22.formation=formation,R22.synthesis=synthesis)
rule <- function(id,x) rules[[substring(id,3)]](x)
