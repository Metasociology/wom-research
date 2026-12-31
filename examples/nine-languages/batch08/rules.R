chance <- function(z) 1/(1+exp(-z))
gap <- function(x) {
 v <- vapply(arity_(x,6),function(a) as.numeric(number(a,-50,50)),0); need(v[5]<v[6]); g <- v[3]+v[4]*v[5:6]; z <- v[1]+v[2]*v[5:6]
 list(logOdds=as.list(g),probability=as.list(chance(z+g)-chance(z)))
}
pooled <- function(x) {
 r <- keyed(arity_(x,1)[[1]],3); who <- heads(r); place <- strs(r,2); t <- opts(r,3,number)
 lapply(seq_along(who),function(i) { k <- place==place[i]&!is.na(t); list(who[i],mean_(t[k]),mean_(t[k&who!=who[i]])) })
}
rules <- list(C11.gap=gap,C11.pooled=pooled)
rule <- function(id,x) rules[[substring(id,3)]](x)
