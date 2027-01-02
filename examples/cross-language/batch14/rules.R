brokerage <- function(x) {
 arity_(x,4); who <- names_(x[[1]]); ego <- at_(who,x[[3]]); g <- graph(who,rows(x[[2]],2)); near <- which(g[ego,]); open <- !g; open[-near,] <- FALSE; open[,-near] <- FALSE; if(!length(near)) open[] <- FALSE; diag(open) <- FALSE; holes <- sum(open)/2
 for(p in rows(x[[4]],2)) { a <- at_(who,p[[1]]); b <- at_(who,p[[2]]); need(open[a,b]); open[a,b] <- open[b,a] <- FALSE }
 list(opportunities=int(holes),used=int(length(x[[4]])))
}
# Sums over pairs with the same human capital, which need no means. The unit is a power of two near the largest difference, so scaling is exact.
category <- function(x) {
 r <- keyed(arity_(x,1)[[1]],4); h <- strs(r,2); a <- nums(r,3,number); b <- nums(r,4,number); first <- match(h,h); p <- max(0,abs(a-a[first])); q <- max(0,abs(b-b[first])); if(p==0||q==0) return(list(correlation=NULL,value=NULL,slope=if(p>0) 0))
 p <- 2^floor(log2(p)); q <- 2^floor(log2(q)); over <- function(u,v) summed(vapply(unique(first),function(k) { i <- first==k; s <- outer(u[i],u[i],`-`); t <- outer(v[i],v[i],`-`); summed((s*t)[lower.tri(s)])/sum(i) },0))
 a <- a/p; b <- b/q; xy <- over(a,b); r <- xy/sqrt(over(a,a)*over(b,b)); list(correlation=r,value=abs(r),slope=xy/over(a,a)*(q/p))
}
contingency <- function(x) { arity_(x,2); few <- whole(x[[2]]); r <- keyed(x[[1]],5); s <- 2*nums(r,3,bit_)+nums(r,4,bit_); compare(s,as.numeric(nums(r,2,whole)>few),nums(r,5,share)) }
rules <- list(F08.brokerage=brokerage,F08.category=category,F08.contingency=contingency)
rule <- function(id,x) rules[[substring(id,3)]](x)
