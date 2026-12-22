// Get from OAI-PMH, write to local file for testing:
service_domain = "canal-u.tv";
service_id = "https://www.canal-u.tv";
service_name = "CANAL U";
XML_FILE = FLUX_DIR + "canalU-oai.xml";

"https://www.canal-u.tv/oai/"
| open-oaipmh(metadataPrefix="oai_dc")
| as-lines
// Clean up invalid xml sign.
| match(pattern="&#0*(?:[0-8]|1[124-9]|2\\d|3[01]|5529[6-9]|55[3-9]\\d{2}|56\\d{3}|57[0-2]\\d{2}|573[0-3]\\d|5734[0-3]|6553[45])", replacement=" ")
| write(XML_FILE);

// Use local file for transformation (un-comment lines above to re-fetch data):

XML_FILE
| open-file
| oersi.ErrorCatcher(file_errors)
| decode-xml
| handle-generic-xml(emitNamespace="true")
| fix(FLUX_DIR + "canalU.fix", *)
| encode-json
| validate-json(output_schema, writeValid=metadata_valid, writeInvalid=metadata_invalid)
| oersi.OersiWriter(backend_api, user=backend_user, pass=backend_pass, log=metadata_responses)
;