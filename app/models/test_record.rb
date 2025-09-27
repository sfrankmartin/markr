class TestRecord < ApplicationRecord
  has_many  :submissions,
            foreign_key: :test_external_id,
            primary_key: :external_id,
            inverse_of:  :test_record

  validates :external_id, presence: true, uniqueness: true
  validates :available_max, presence: true,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }
end
