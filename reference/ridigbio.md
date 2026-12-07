# Retrieve data from the iDigBio specimen data repository.

Retrieve data from the iDigBio specimen data repository.

## About

With this package you can retrieve iDigBio specimen and media records.
iDigBio publishes its records to GBIF, and ridigbio searches them there
with the rgbif package, limited to the iDigBio network, returning the
same field names as the original iDigBio API.

iDigBio contains nearly 30 million data records on museum specimens held
at United States institutions. It also holds nearly 5 million images of
these specimens.

## Getting Started

The main function is
[`idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
and reviewing its documenation first with
[`?idig_search_records`](https://idigbio.github.io/ridigbio/reference/idig_search_records.md)
is recommended.

## Limitations

This package does not yet provide an interface to the mapping or the
download APIs.

## Citing

To cite the ridigbio package in your work, please use the following
format:

Michonneau F, Collins M, Chamberlain SA (2016). ridigbio: An interface
to iDigBio's search API that allows downloading specimen records. R
package version 0.3.8. https://github.com/iDigBio/ridigbio

## Author

Francois Michonneau <francois.michonneau@gmail.com>

Matthew Collins <mcollins@acis.ufl.edu>
