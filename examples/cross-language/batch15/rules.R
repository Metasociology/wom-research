said <- function(v) if(is.null(v)) NA else bit_(v)==1
answer <- function(v) if(is.na(v)) NULL else v
claim <- function(x) {
 arity_(x,5); d <- vapply(list_(x[[1]]),str_,""); o <- vapply(list_(x[[2]]),str_,""); need(length(d)>0&&length(o)>0); t <- if(is.null(x[[3]])) NA else { arity_(x[[3]],2); number(x[[3]][[1]])<number(x[[3]][[2]]) }
 c_ <- c(!any(d%in%o),t,said(x[[4]]),said(x[[5]])); list(separate=c_[1],ordered=answer(c_[2]),rivals=answer(c_[3]),origin=answer(c_[4]),ready=answer(all(c_)))
}
hiring <- function(x) {
 arity_(x,4); m <- whole(x[[1]]); o <- whole(x[[2]]); j <- whole(x[[3]]); closed <- bit_(x[[4]])==1; n <- if(closed) m else m+o; chance <- if(n==0) 0 else min(j,n)/n
 list(members=if(m>0) chance,outsiders=if(o>0) { if(closed) 0 else chance })
}
loan <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],3); w <- nums(r,2,bit_); m <- nums(r,3,bit_); complete <- bit_(x[[2]])==1; received <- bit_(x[[3]])==1; able <- any(w==1&m==1); need(able||!received||!complete)
 list(willing=int(sum(w)),feasible=if(able||received) TRUE else if(complete) FALSE,received=received)
}
motives <- function(x) {
 arity_(x,4); who <- if(!is.null(x[[1]])) str_(x[[1]]); need(is.null(who)||who%in%c("nobody","recipient","community")); g <- said(x[[2]]); b <- said(x[[3]]); s <- said(x[[4]])
 is <- function(w) is.null(who)||who==w; not <- function(v,k) !identical(v,k); plain <- is("recipient")&&not(g,TRUE)
 as.list(c("bounded solidarity","enforceable trust","market exchange","reciprocity","value introjection")[c(is("nobody")&&not(b,FALSE),is("community")||is("recipient")&&not(g,FALSE),plain&&not(s,FALSE),plain&&not(s,TRUE),is("nobody")&&not(b,TRUE))])
}
rules <- list(F10.claim=claim,F10.hiring=hiring,F10.loan=loan,F10.motives=motives)
rule <- function(id,x) rules[[substring(id,3)]](x)
