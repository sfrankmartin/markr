class TestRecord < ApplicationRecord
  has_many  :submissions,
            foreign_key: :test_external_id,
            primary_key: :external_id,
            inverse_of:  :test_record

  validates :external_id, presence: true, uniqueness: true
  validates :available_max, presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def self.ingest_group!(ext_id, rows)
    test = lock.find_or_create_by!(external_id: ext_id) { |t| t.available_max = 0 }

    new_max = test.available_max || 0
    rows.each do |row|
      sub = test.ingest_row!(row)
      new_max = sub.available if sub.available > new_max
    end

    test.available_max = [ test.available_max, new_max ].max
    test.save!
  end

  def ingest_row!(row)
    sub = submissions.lock.find_or_initialize_by(student_number: row.student_number)

    sub.test_external_id = external_id

    sub.obtained    = [ sub.obtained    || -Float::INFINITY,  row.obtained    ].max
    sub.available   = [ sub.available   || -Float::INFINITY,  row.available   ].max
    sub.scanned_on  = [ sub.scanned_on  || Time.at(0),        row.scanned_on  ].max

    sub.save!
    sub
  end
end
