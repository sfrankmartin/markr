class Submission < ApplicationRecord
  belongs_to  :test_record,
              foreign_key: :test_external_id,
              primary_key: :external_id,
              inverse_of:  :submissions

  validates   :student_number, :test_external_id, :scanned_on,
              presence: true
  validates   :obtained, :available,
              presence: true,
              numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate    :obtained_does_not_exceed_available

  def obtained_does_not_exceed_available
    return if available.nil? || obtained.nil?
    errors.add(:obtained, "can't be more than :available") if obtained > available
  end
end
