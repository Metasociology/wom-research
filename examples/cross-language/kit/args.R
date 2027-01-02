# Domain checks, graphs and comparisons that the argument rules share.
number <- function(x,lo=-1e9,hi=1e9) { real_(x); need(x>=lo&&x<=hi); x }
whole <- function(x) count_(x,1e6)
share <- function(x) number(x,0,1)
rows <- function(x,n) { list_(x); for(r in x) arity_(r,n); x }
names_ <- function(x) { need(every(list_(x),isname)); s <- as.character(unlist(x)); need(!anyDuplicated(s)); s }
heads <- function(r) as.character(unlist(lapply(r,function(t) str_(t[[1]]))))
keyed <- function(x,n) { need(!anyDuplicated(heads(rows(x,n)))); x }
nums <- function(r,i,f) vapply(r,function(t) as.numeric(f(t[[i]])),0)
strs <- function(r,i) as.character(unlist(lapply(r,function(t) str_(t[[i]]))))
opts <- function(r,i,f) vapply(r,function(t) if(is.null(t[[i]])) NA_real_ else as.numeric(f(t[[i]])),0)
sorted <- function(x) sort(x,method="radix")
at_ <- function(names,v) { i <- match(str_(v),names); need(!is.na(i)); i }
graph <- function(names,ties,directed=FALSE) {
 n <- length(names); g <- matrix(FALSE,n,n)
 for(t in ties) { i <- at_(names,t[[1]]); j <- at_(names,t[[2]]); need(i!=j&&!g[i,j]); g[i,j] <- TRUE; if(!directed) g[j,i] <- TRUE }
 g
}
# Distance from s to everybody, NA when out of reach.
steps <- function(g,s,inside=rep(TRUE,nrow(g))) {
 d <- rep(NA_real_,nrow(g)); d[s] <- 0; q <- s
 while(length(q)) { i <- q[1]; q <- q[-1]; j <- which(g[i,]&is.na(d)&inside); d[j] <- d[i]+1; q <- c(q,j) }
 d
}
components <- function(g,inside=rep(TRUE,nrow(g))) {
 out <- list(); seen <- integer()
 for(i in seq_len(nrow(g))) if(inside[i]&&!i%in%seen) { c1 <- which(!is.na(steps(g,i,inside))); out[[length(out)+1]] <- c1; seen <- c(seen,c1) }
 out
}
# Neumaier's sum. It keeps the digits that a small number loses beside a large one.
summed <- function(x) { s <- c1 <- 0; for(v in x) { t <- s+v; c1 <- c1+(if(abs(s)>=abs(v)) s-t+v else v-t+s); s <- t }; s+c1 }
# Takes x1, y1, x2, y2 and so on. Gives x1*y1 + x2*y2 + ..., with every number as the shortest decimal that stands for it, rounded once at the end. So .3 - .2 - .1 is zero.
written <- function(x) {
 for(p in 0:16) { s <- sprintf("%.*e",p,abs(x)); if(abs(as.numeric(s)-abs(x))<=1e-15*abs(x)&&nearest(s)==abs(x)) break }
 m <- strsplit(s,"e")[[1]]; list(d=rev(as.numeric(strsplit(sub(".","",m[1],fixed=TRUE),"")[[1]])),p=as.numeric(m[2])-p)
}
exact <- function(...) {
 v <- c(...); z <- numeric(800); carry <- function(z) { for(k in 1:799) { z[k+1] <- z[k+1]+z[k]%/%10; z[k] <- z[k]%%10 }; z }
 for(i in seq(1,length(v),2)) { a <- written(v[i]); b <- written(v[i+1]); s <- if((v[i]<0)!=(v[i+1]<0)) -1 else 1; for(j in seq_along(b$d)) { k <- 760+a$p+b$p+seq_along(a$d)+j-1; z[k] <- z[k]+s*a$d*b$d[j] } }
 z <- carry(z); s <- ""; if(z[800]<0) { z <- carry(-z); s <- "-" }
 top <- which(rev(z)>0); if(!length(top)) return(0); as.numeric(paste0(s,paste(rev(z)[top[1]:min(800,top[1]+24)],collapse=""),"e",800-top[1]-min(24,800-top[1])-760))
}
mean_ <- function(x) if(length(x)) summed(x)/length(x) else NULL
minus <- function(a,b) if(is.null(a)||is.null(b)) NULL else a-b
# s stratum, g first or second group, y outcome. The gap within strata is weighted by their size.
compare <- function(s,g,y) {
 a <- numeric(); b <- k <- 0
 for(z in unique(s)) { p <- y[s==z&g==0]; q <- y[s==z&g==1]; if(length(p)&&length(q)) { w <- length(p)+length(q); a <- c(a,(mean_(p)-mean_(q))*w); b <- b+w; k <- k+1 } }
 list(raw=minus(mean_(y[g==0]),mean_(y[g==1])),adjusted=ratio(summed(a),b),strata=int(k))
}
# f holds one row per person and one column per factor.
jointly <- function(f,y,names) structure(lapply(seq_along(names),function(k) compare(apply(f[,-k,drop=FALSE],1,paste,collapse=" "),1-f[,k],y)),names=names)
