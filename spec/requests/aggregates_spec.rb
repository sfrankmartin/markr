require "rails_helper"
RSpec.describe "Aggregates", type: :request do
  before do
    headers = { "CONTENT_TYPE" => "text/xml+markr" }
    post "/import", params: <<~XML, headers: headers
      <mcq-test-results>
        <mcq-test-result scanned-on="2017-12-04T12:12:10+11:00">
          <first-name>A</first-name><last-name>X</last-name>
          <student-number>S1</student-number><test-id>TZ</test-id>
          <summary-marks available="19" obtained="10" />
        </mcq-test-result>
        <mcq-test-result scanned-on="2017-12-04T12:12:10+11:00">
          <first-name>B</first-name><last-name>Y</last-name>
          <student-number>S2</student-number><test-id>TZ</test-id>
          <summary-marks available="20" obtained="18" />
        </mcq-test-result>
      </mcq-test-results>
    XML
  end

  it "returns count, mean, min, max, and p25/p50/p75 using discrete percentiles" do
    # The denominator to calculate percentiles is stored at TestRecord.available_max,
    # making it so the first submission in this spec is correctly treated as 10/20.
    # 10/20 = 50.0%, 18/20 = 90.0%
    get "/results/TZ/aggregate"
    json = JSON.parse(response.body)

    expect(json.keys).to include("count", "mean", "min", "max", "p25", "p50", "p75")

    expect(json["count"]).to eq(2)
    expect(json["mean"]).to be_within(1e-6).of(70.0)
    expect(json["min"]).to be_within(1e-6).of(50.0)
    expect(json["max"]).to be_within(1e-6).of(90.0)

    # Percentiles (discrete) calculated as:
    # p25 = rank ceil(0.25 * 2) = 1 -> 50.0
    # p50 = rank ceil(0.50 * 2) = 1 -> 50.0
    # p75 = rank ceil(0.25 * 2) = 2 -> 90.0
    expect(json["p25"]).to be_within(1e-6).of(50.0)
    expect(json["p50"]).to be_within(1e-6).of(50.0)
    expect(json["p75"]).to be_within(1e-6).of(90.0)
  end
end
