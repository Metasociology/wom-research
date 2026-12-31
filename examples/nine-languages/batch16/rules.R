access <- function(x) {
 arity_(x,2); r <- keyed(x[[1]],2); v <- nums(r,2,function(y) as.numeric(number(y,0))); used <- if(!is.null(x[[2]])) v[at_(heads(r),x[[2]])]
 list(highest=if(length(v)) max(v),count=int(length(v)),range=if(length(v)) max(v)-min(v),used=used)
}
# Figure 1, printed page 473. A minus sign marks an arrow printed as negative.
arrows_ <- list(origin="network",extensity="network",education=c("network","contact","attained"),network=c("-tie","contact","attained"),tie="-contact",contact="attained",attained=character())
follow <- function(path,here,end,sign) if(here==end) list(list(path,sign)) else do.call(c,c(list(list()),lapply(arrows_[[here]],function(s) { to <- sub("^-","",s); follow(paste0(path,">",to),to,end,if(startsWith(s,"-")) -sign else sign) })))
routes <- function(x) {
 arity_(x,2); a <- str_(x[[1]]); b <- str_(x[[2]]); need(a%in%names(arrows_)&&b%in%names(arrows_)&&a!=b); f <- follow(a,a,b,1)
 lapply(f[order(vapply(f,`[[`,"",1),method="radix")],function(p) list(p[[1]],int(p[[2]])))
}
# Differences do not change when every status is counted from the first one. Large values that lie close together keep their digits.
propositions <- function(x) {
 r <- keyed(arity_(x,1)[[1]],5); o <- nums(r,2,bit_); w <- opts(r,3,bit_); k <- opts(r,4,bit_); y <- nums(r,5,function(v) as.numeric(number(v,0))); need(all(is.na(w)==is.na(k))); u <- !is.na(k); if(length(y)) y <- y-y[1]
 list(resources=compare(o[u],1-k[u],y[u]),tie=compare(o[u],1-w[u],k[u]),position=minus(mean_(k[u&o==1]),mean_(k[u&o==0])),informal=minus(mean_(y[u]),mean_(y[!u])))
}
process <- function(x) {
 arity_(x,4); v <- vapply(x[1:3],bit_,0); g <- if(!is.null(x[[4]])) bit_(x[[4]]); need(v[2]<=v[1]&&v[3]<=v[2]&&(is.null(g)||g<=v[3])); list(capital=v[3]==1,processed=int(v[2]+v[3]),returned=if(!is.null(g)) g==1)
}
rules <- list(F11.access=access,F11.routes=routes,F11.propositions=propositions,F12.process=process)
rule <- function(id,x) rules[[substring(id,3)]](x)
