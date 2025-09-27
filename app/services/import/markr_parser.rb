module Import
  class WrongRootError < StandardError; end

  Row = Data.define(:student_number, :test_external_id, :available, :obtained, :scanned_on)

  class MarkrParser
    def self.call(xml)
      doc = Nokogiri::XML(xml) { |x| x.strict.noblanks }
      root = doc.at_xpath("/mcq-test-results")
      raise WrongRootError unless root

      root.xpath("mcq-test-result").map do |node|
        Row.new(
          node.at_xpath("student-number")&.text&.strip,
          node.at_xpath("test-id")&.text&.strip,
          Integer(node.at_xpath("summary-marks")&.[]("available")),
          Integer(node.at_xpath("summary-marks")&.[]("obtained")),
          node["scanned-on"] && Time.iso8601(node["scanned-on"])
        )
      end
    end
  end
end
