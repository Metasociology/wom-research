# Supply paths as arguments so spaces and quotes need no source-code escaping.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==2)
options(encoding="UTF-8")
source(file.path(args[1],"kit.R"),encoding="UTF-8")
source(file.path(args[1],"args.R"),encoding="UTF-8")
source(args[2],encoding="UTF-8")
serve(rule)
