act <- function(x) {
 arity_(x,7); who <- sorted(names_(x[[1]])); m <- at_(who,x[[5]]); net <- function(k) graph(who,rows(x[[k]],2)); old <- net(2); now <- net(3); hidden <- net(4); met <- net(7); n <- length(who)
 need(!any((hidden|met)&old)&&!any(hidden[m,]|met[m,])&&all(old[m,rowSums(met)>0])); passed <- matrix(FALSE,n,n)
 for(f in rows(x[[6]],3)) { i <- at_(who,f[[1]]); j <- at_(who,f[[2]]); need(at_(who,f[[3]])==m&&i!=j&&old[m,i]&&old[m,j]); passed[i,j] <- passed[j,i] <- TRUE }
 up <- row(old)<col(old); e <- which(t(outer(old[m,],old[m,],`&`)&!old&up),arr.ind=TRUE); pairs <- lapply(seq_len(nrow(e)),function(k) { i <- e[k,2]; j <- e[k,1]
  list(who[i],who[j],if(hidden[i,j]) "undetermined" else if(now[i,j]) { if(met[i,j]) "catalyst" else "closed without record" } else if(met[i,j]) "introduced, no tie yet" else if(passed[i,j]) "middleman" else "position only") })
 list(pairs=pairs,before=int(sum(!hidden[e])),after=int(sum(outer(now[m,],now[m,],`&`)&!now&up)))
}
depend <- function(x) {
 arity_(x,3); who <- names_(x[[1]]); g <- graph(who,rows(x[[2]],2)); m <- at_(who,x[[3]]); n <- length(who); d <- vapply(seq_len(n),function(i) steps(g,i),numeric(n)); d <- matrix(d,n)
 # The number of walks as long as the distance is the number of shortest paths.
 ways <- diag(n); w <- diag(n); for(k in seq_len(n-1)) { w <- w%*%(g+0); hit <- !is.na(d)&d==k; ways[hit] <- w[hit] }
 through <- numeric(); lost <- 0; rest <- seq_len(n)!=m
 for(p in which(rest)) { cut <- steps(g,p,rest); for(q in which(rest&seq_len(n)<p&!is.na(d[p,]))) { if(isTRUE(d[p,m]+d[m,q]==d[p,q])) through <- c(through,ways[p,m]*ways[m,q]/ways[p,q]); if(is.na(cut[q])) lost <- lost+1 } }
 list(through=summed(through),lost=int(lost))
}
sides <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],2); who <- heads(r); side <- strs(r,2); ties <- rows(x[[2]],2); g <- graph(who,ties); a <- b <- k <- character(); broker <- integer()
 for(f in rows(x[[3]],3)) { v <- vapply(f,function(s) at_(who,s),1L); need(v[1]!=v[2]&&g[v[3],v[1]]&&g[v[3],v[2]]); broker <- c(broker,v[3]); a <- c(a,side[v[1]]); b <- c(b,side[v[2]]); k <- c(k,"flow") }
 for(t in ties) { v <- vapply(t,function(s) at_(who,s),1L); if(!any(v%in%broker)) { a <- c(a,side[v[1]]); b <- c(b,side[v[2]]); k <- c(k,"tie") } }
 s <- sorted(unique(side)); i <- pmin(match(a,s),match(b,s)); j <- pmax(match(a,s),match(b,s)); keep <- unique(data.frame(i,j)[i<j,]); keep <- keep[order(keep$i,keep$j),]
 lapply(seq_len(nrow(keep)),function(h) { z <- i==keep$i[h]&j==keep$j[h]; list(s[keep$i[h]],s[keep$j[h]],int(sum(z&k=="flow")),int(sum(z&k=="tie"))) })
}
# Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
trust <- function(x) {
 r <- keyed(arity_(x,1)[[1]],4); g <- nums(r,2,bit_); k <- nums(r,3,bit_); y <- nums(r,4,function(v) as.numeric(number(v))); if(length(y)) y <- y-y[1]; cost <- function(z) minus(mean_(y[g==1&k==z]),mean_(y[g==0&k==z]))
 list(cohesive=cost(1),loose=cost(0),difference=minus(cost(1),cost(0)))
}
rules <- list(F15.act=act,F15.depend=depend,F15.sides=sides,F15.trust=trust)
rule <- function(id,x) rules[[substring(id,3)]](x)
