amount <- function(v) as.numeric(number(v,0))
# Amounts are compared as written, so .1 and .7 together reach .8.
over <- function(limit,x) exact(limit,-1,rbind(x,rep(1,length(x))))
sanction <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],3); who <- heads(r); hurt <- nums(r,2,bit_)==1
 if(islist(x[[2]])) { tasks <- names_(x[[2]]); need(length(tasks)>0); held <- lapply(r,function(v) as.character(unlist(lapply(list_(v[[3]]),str_)))); enough <- function(g) all(tasks%in%unlist(held[g])) }
 else { limit <- amount(x[[2]]); need(limit>0); held <- nums(r,3,amount); enough <- function(g) over(limit,held[g])>=0 }
 harmed <- which(hurt); alone <- sorted(who[harmed[vapply(harmed,enough,TRUE)]])
 joint <- if(is.null(x[[3]])) { if(length(harmed)>1&&enough(harmed)) NULL else FALSE } else any(vapply(components(graph(who,rows(x[[3]],2)),hurt),function(g) length(g)>1&&enough(g),TRUE))
 list(externality=length(harmed)>0,alone=as.list(alone),joint=joint,possible=if(length(alone)) TRUE else joint)
}
credit <- function(x) { r <- keyed(arity_(x,1)[[1]],3); n <- nums(r,2,amount); t <- opts(r,3,share); at <- function(u) summed(n*ifelse(is.na(t),u,t)); list(outstanding=summed(n),callable=list(at(0),at(1))) }
family <- function(x) { arity_(x,3); a <- amount(x[[1]]); b <- amount(x[[2]]); r <- share(x[[3]]); need(a<=b); list(product=(b-a)*r,minimum=min(b,r)-min(a,r),additive=b-a) }
invest <- function(x) {
 arity_(x,3); cost <- amount(x[[1]]); own <- amount(x[[2]]); others <- vapply(list_(x[[3]]),amount,0); alone <- own>cost; both <- over(cost,c(own,others))>0
 list(alone=alone,together=both,underinvestment=both&&!alone)
}
rules <- list(F06.sanction=sanction,F06.credit=credit,F06.family=family,F06.invest=invest)
rule <- function(id,x) rules[[substring(id,3)]](x)
