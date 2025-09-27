require "rails_helper"

RSpec.describe "Import", type: :request do
  let(:xml) do
    <<~XML
      <mcq-test-results>
        <mcq-test-result scanned-on="2017-12-04T12:12:10+11:00">
          <first-name>Jane</first-name>
          <last-name>Austen</last-name>
          <student-number>521585128</student-number>
          <test-id>1234</test-id>
          <summary-marks available="20" obtained="13" />
        </mcq-test-result>
      </mcq-test-results>
    XML
  end

  it "checks that tests run at all" do
    expect(1).to eq(1)
  end

  it "ingests with correct content type" do
    post '/import', params: xml, headers: { "CONTENT_TYPE" => 'text/xml+markr' }

    # Check the record was created
    expect(response).to have_http_status(:created)
    expect(JSON.parse(response.body)['ingested']).to eq(1)
    expect(Submission.count).to eq(1)
    expect(TestRecord.count).to eq(1)

    # Check the record has the right relationship
    t = TestRecord.first
    s = Submission.first
    expect(t.submissions.first).to eq(s)

    # Check the Submission entry has the right data
    expect(s.student_number).to eq("521585128")
    expect(s.test_external_id).to eq("1234")
    expect(s.obtained).to eq(13)
    expect(s.available).to eq(20)
    expect(s.scanned_on).to eq(Time.parse("2017-12-04T12:12:10+11:00"))

    # Check the TestRecord entry has the right data
    expect(t.available_max).to eq(20)
  end

  it "rejects content type unless 'text/xml+markr'" do
    post '/import', params: xml, headers: { "CONTENT_TYPE" => "application/json" }

    expect(response).to have_http_status(:unsupported_media_type)
  end

  it "rejects malformed doc atomically" do
    bad_xml = xml.gsub("student-number", "student_num")
    post "/import", params: bad_xml, headers: { "CONTENT_TYPE" => 'text/xml+markr' }

    expect(response).to have_http_status(:unprocessable_content)
    expect(Submission.count).to eq(0)
  end

  it "keeps best of duplicates" do
    two = <<~XML
      <mcq-test-results>
        <mcq-test-result scanned-on="2017-12-04T12:12:10+11:00">
          <first-name>Jane</first-name>
          <last-name>Austen</last-name>
          <student-number>S1</student-number>
          <test-id>T1</test-id>
          <summary-marks available="10" obtained="7" />
        </mcq-test-result>
        <mcq-test-result scanned-on="2017-12-04T12:13:10+11:00">
          <first-name>Jane</first-name>
          <last-name>Austen</last-name>
          <student-number>S1</student-number>
          <test-id>T1</test-id>
          <summary-marks available="12" obtained="6" />
        </mcq-test-result>
      </mcq-test-results>
    XML

    post "/import", params: two, headers: { "CONTENT_TYPE" => 'text/xml+markr' }

    expect(response).to have_http_status(:created)

    s = Submission.find_by(student_number: "S1", test_external_id: "T1")
    expect(s.obtained).to  eq(7)  # <- should keep the biggest result on conflict
    expect(s.available).to eq(12) # <- ditto

    t = TestRecord.find_by(external_id: "T1")
    expect(t.available_max).to eq(12)
  end
end
