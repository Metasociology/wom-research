# Table 5, thousandths of log odds and standard errors.
FORMS <- c("bonding","bridging"); MODELS <- c("alone","together","own ties","race"); GROUPS <- c("Black","Asian","Native","Other")
MAIN <- list(rbind(c(-127,32),c(-151,35),c(-101,36),c(-196,39)),rbind(c(21,41),c(-53,39),c(-43,39),c(-70,43)))
MORE <- list(rbind(c(296,107),c(-190,224),c(-20,216),c(248,101)),rbind(c(153,96),c(-179,226),c(-44,241),c(-35,110)))
association <- function(x) {
 arity_(x,2); r <- MAIN[[at_(FORMS,x[[1]])]][at_(MODELS,x[[2]]),]; lim <- 100*r[1]+c(-196,196)*r[2]; b <- r[1]/1e3
 list(logOdds=b,interval=as.list(lim/1e5),oddsRatio=exp(b),oddsInterval=as.list(exp(lim/1e5)),differs=lim[1]>0||lim[2]<0)
}
race <- function(x) { arity_(x,2); f <- at_(FORMS,x[[1]]); r <- MORE[[f]][at_(GROUPS,x[[2]]),]; b <- (MAIN[[f]][4,1]+r[1])/1e3; list(logOdds=b,oddsRatio=exp(b),interaction=as.list(r/1e3)) }
levels_ <- function(x) { r <- keyed(arity_(x,1)[[1]],4); jointly(cbind(nums(r,2,bit_),nums(r,3,bit_)),nums(r,4,bit_),c("community","own")) }
rules <- list(C10.association=association,C10.race=race,C10.levels=levels_)
rule <- function(id,x) rules[[substring(id,3)]](x)
