marks <- function(r,k) matrix(vapply(seq_len(k),function(j) nums(r,j+1,bit_),numeric(length(r))),length(r),k)
clustering <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],2); n <- length(r); need(n>=1&&n<=12); s <- marks(r,1)[,1]; d <- whole(x[[3]]); need(d>=1); g <- graph(heads(r),rows(x[[2]],2))
 near <- matrix(vapply(seq_len(n),function(i) as.numeric(steps(g,i)%in%d),numeric(n)),n,n); k <- sum(s)
 # Whole numbers of contacts, and of those with smokers, for every placement of the same number of smokers. One column holds one placement.
 sets <- if(k) combn(n,k,function(i) as.numeric(seq_len(n)%in%i)) else matrix(0,n,1); sets <- matrix(sets,n); hits <- colSums(sets*(near%*%sets)); size <- colSums(sets*rowSums(near))
 h <- sum(s*(near%*%s)); a <- sum(s*rowSums(near)); if(a==0) return(list(observed=NULL,expected=NULL,excess=NULL,asClustered=NULL))
 ok <- size>0; e <- mean_(hits[ok]/size[ok]); list(observed=h/a,expected=e,excess=if(e==0) NULL else h/a/e-1,asClustered=sum(hits[ok]*a>=h*size[ok])/sum(ok))
}
# Cells are both quit, ego only, alter only, neither.
lag_ <- function(s,e,a,k) {
 use <- s[e,2]==1&s[a,k]==1; t <- tabulate((1+2*s[e,3]+s[a,k+1])[use],4)
 list(table=ints(t),difference=minus(ratio(t[1],t[1]+t[3]),ratio(t[2],t[2]+t[4])))
}
direction <- function(x) {
 arity_(x,2); r <- keyed(x[[1]],4); s <- marks(r,3); g <- graph(heads(r),rows(x[[2]],2),TRUE); f <- function(e,a) list(same=lag_(s,e,a,2),prior=lag_(s,e,a,1))
 one <- which(g&!t(g),arr.ind=TRUE); both <- which(g&t(g),arr.ind=TRUE); list(named=f(one[,1],one[,2]),namedBy=f(one[,2],one[,1]),mutual=f(both[,1],both[,2]))
}
collective <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],3); n <- length(r); need(n>0); s <- marks(r,2); w <- lapply(1:2,function(k) components(graph(heads(r),rows(x[[k+1]],2)),s[,k]==1))
 z <- lapply(w,function(c1) sort(as.numeric(lengths(c1)))); kept <- vapply(w[[1]],function(c1) mean(s[c1,2]),0)
 list(prevalence=lapply(z,function(k) sum(k)/n),sizes=lapply(z,ints),meanSize=lapply(z,mean_),whole=int(sum(kept==0)),partial=int(sum(kept>0&kept<1)))
}
position <- function(x) {
 arity_(x,2); r <- keyed(x[[1]],2); n <- length(r); need(n>=2&&n<=12); s <- marks(r,1)[,1]; g <- graph(heads(r),rows(x[[2]],2)); need(!anyNA(steps(g,1)))
 # Square A+I again and again. A power of a million separates nearly equal roots.
 m <- g+diag(n); for(i in 1:20) { m <- m%*%m; m <- m/max(m) }
 v <- m[,1]/max(m[,1]); a <- mean_(v[s==1]); b <- mean_(v[s==0]); list(smokers=a,others=b,difference=minus(a,b))
}
explanations <- function(x) {
 arity_(x,2); m <- str_(x[[1]]); need(m%in%c("selection","shared","influence")); e <- number(x[[2]],0,.5)
 list(observed=1-e,assignedTies=if(m=="selection") .5 else 1-e,separateSettings=if(m=="shared") .5 else 1-e,contactEffect=if(m=="influence") 1-2*e else 0)
}
rules <- list(C12.clustering=clustering,C12.direction=direction,C12.collective=collective,C12.position=position,C12.explanations=explanations)
rule <- function(id,x) rules[[substring(id,3)]](x)
