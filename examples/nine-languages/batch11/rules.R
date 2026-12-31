control <- function(x) { r <- keyed(arity_(x,1)[[1]],5); t <- nums(r,2,bit_); e <- nums(r,3,bit_)*nums(r,4,bit_); y <- nums(r,5,function(v) number(v,0)); list(efficacy=compare(t,1-e,y),ties=compare(e,1-t,y)) }
tasks <- function(x) {
 r <- rows(arity_(x,1)[[1]],3); p <- strs(r,1); t <- strs(r,2); v <- opts(r,3,bit_); need(!anyDuplicated(data.frame(p,t)))
 lapply(sorted(unique(t)),function(k) { g <- v[t==k&!is.na(v)]; list(k,mean_(g),int(length(g))) })
}
places <- function(x) {
 arity_(x,2); r <- keyed(x[[2]],2); names <- heads(r); size <- nums(r,2,whole); need(all(size>0)); e <- rows(x[[1]],2); h <- vapply(e,function(v) at_(names,v[[1]]),1L); p <- vapply(e,function(v) at_(names,v[[2]]),1L)
 lapply(seq_along(names),function(i) list(names[i],sum(p==i)/size[i],sum(h==i)/size[i]))
}
feedback <- function(x) {
 arity_(x,6); v <- vapply(x[1:5],function(a) as.numeric(number(a,-10,10)),0); n <- count_(x[[6]],50); need(n>0)
 # Two paths that cancel must leave nothing, since later periods multiply what is left.
 whole_ <- exact(v[2],1,v[3],v[4]); first <- whole_*v[1]; g <- 0; e <- y <- numeric()
 for(k in seq_len(n)) { e <- c(e,v[3]*v[1]+v[5]*(first*g)); g <- 1+v[4]*v[5]*g; y <- c(y,first*g) }
 list(efficacy=as.list(e),violence=as.list(y),mediated=if(first==0) NULL else exact(v[3],v[4])/whole_)
}
rules <- list(C23.control=control,C23.tasks=tasks,C23.places=places,C23.feedback=feedback)
rule <- function(id,x) rules[[substring(id,3)]](x)
