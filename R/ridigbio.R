##' Retrieve data from the iDigBio specimen data repository.
##' 
##' @section About:
##' 
##' With this package you can retrieve iDigBio specimen and media records.
##' iDigBio publishes its records to GBIF, and ridigbio searches them there
##' with the rgbif package, limited to the iDigBio network, returning the same
##' field names as the original iDigBio API.
##' 
##' iDigBio contains nearly 30 million data records on museum specimens held at
##' United States institutions. It also holds nearly 5 million images of these
##' specimens.
##'
##' @section Getting Started:
##' 
##' The main function is \code{\link{idig_search_records}} and reviewing its
##' documenation first with \code{?idig_search_records} is recommended.
##'
##' @section Limitations:
##' 
##' This package does not yet provide an interface to the mapping or the 
##' download APIs.
##'
##' @section Citing:
##' 
##' To cite the ridigbio package in your work, please use the following format:
##' 
##' Michonneau F, Collins M, Chamberlain SA (2016). ridigbio: An interface to iDigBio's search API that allows downloading specimen records. R package version 0.3.8. https://github.com/iDigBio/ridigbio
##'
##' @name ridigbio
##' @title Retrieve data from the iDigBio specimen data repository.
##' @author Francois Michonneau \email{francois.michonneau@@gmail.com}
##' @author Matthew Collins \email{mcollins@@acis.ufl.edu}
NULL