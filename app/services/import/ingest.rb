module Import
  Result = Data.define(:count)

  class Ingest
    def self.call(rows)
      ApplicationRecord.transaction do
        rows.group_by(&:test_external_id).each do |ext_id, group|
          TestRecord.ingest_group!(ext_id, group)
        end
      end
      Result.new(rows.size)
    end
  end
end
