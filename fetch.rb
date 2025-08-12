#!/usr/bin/ruby

require 'nokogiri'
require 'pry'
require 'uri'
require 'open-uri'
require 'csv'

arks = File.open('arks').readlines

hashes = []

arks.each do |ark|
  ark.strip!

  dspace_token = "blah"
  headers = { "rest-dspace-token" => dspace_token }

  dataspace_url = "https://dataspace.princeton.edu/rest/handle/#{ark}?expand=metadata"

  doc = URI.open(dataspace_url, headers)
  # this will work if we can bypass bots
  #doc = Nokogiri::HTML(URI.open(dataspace_url, headers)) 
  filename = "#{ark}.xml"
  hash_vals = Hash.new {|h, k| h[k] = ''}

  doc = Nokogiri::XML(open(filename))
  doc.xpath("//metadata").each do |element|
    if element.children.first.name == "key"
      hash_vals[element.children.first.text.to_sym] << "#{element.children.last.text}|"
    end 
  end
  hashes << hash_vals
end


column_names = [
  :"dc.contributor",
  :"dc.contributor.advisor",
  :"dc.contributor.author",
  :"dc.contributor.editor",
  :"dc.contributor.funder",
  :"dc.contributor.illustrator",
  :"dc.contributor.other",
  :"dc.contributor.translator",
  :"dc.coverage",
  :"dc.coverage.spatial",
  :"dc.coverage.temporal",
  :"dc.creator",
  :"dc.date",
  :"dc.date.accessioned",
  :"dc.date.available",
  :"dc.date.copyright",
  :"dc.date.created",
  :"dc.date.issued",
  :"dc.date.submitted",
  :"dc.date.updated",
  :"dc.description",
  :"dc.description.abstract",
  :"dc.description.provenance",
  :"dc.description.sponsorship",
  :"dc.description.statementofresponsibility",
  :"dc.description.tableofcontents",
  :"dc.description.uri",
  :"dc.description.version",
  :"dc.format",
  :"dc.format.extent",
  :"dc.format.medium",
  :"dc.format.mimetype",
  :"dc.identifier",
  :"dc.identifier.citation",
  :"dc.identifier.govdoc",
  :"dc.identifier.isan",
  :"dc.identifier.isbn",
  :"dc.identifier.ismn",
  :"dc.identifier.issn",
  :"dc.identifier.other",
  :"dc.identifier.sici",
  :"dc.identifier.slug",
  :"dc.identifier.uri",
  :"dc.language",
  :"dc.language.iso",
  :"dc.language.rfc3066",
  :"dc.provenance",
  :"dc.publisher.corporate",
  :"dc.publisher.place",
  :"dc.publisher",
  :"dc.relation",
  :"dc.relation.haspart",
  :"dc.relation.hasversion",
  :"dc.relation.isbasedon",
  :"dc.relation.ispartof",
  :"dc.relation.ispartofseries",
  :"dc.relation.isreferencedby",
  :"dc.relation.isreplacedby",
  :"dc.relation.isversionof",
  :"dc.relation.replaces",
  :"dc.relation.requires",
  :"dc.relation.uri",
  :"dc.rights",
  :"dc.rights.accessRights",
  :"dc.rights.holder",
  :"dc.rights.license",
  :"dc.rights.uri",
  :"dc.source",
  :"dc.source.uri",
  :"dc.subject",
  :"dc.subject.classification",
  :"dc.subject.ddc",
  :"dc.subject.lcc",
  :"dc.subject.lcsh",
  :"dc.subject.mesh",
  :"dc.subject.other",
  :"dc.title",
  :"dc.title.alternative",
  :"dc.type",
  :"pu.projectgrantnumber",
  :"pu.depositor"
]
  s=CSV.generate do |csv|
  csv << column_names
  hashes.each do |x|
    csv << x.values_at(*column_names)
  end
end

File.write('the_file.csv', s)

