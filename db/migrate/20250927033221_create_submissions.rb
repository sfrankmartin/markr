class CreateSubmissions < ActiveRecord::Migration[8.0]
  def change
    create_table :submissions, id: :bigserial do |t|
      t.string :student_number, null: false
      t.string :test_external_id, null: false
      t.integer :obtained, null: false
      t.integer :available, null: false
      t.datetime :scanned_on, null: false

      t.timestamps
    end

    add_foreign_key :submissions, :test_records, column: :test_external_id, primary_key: :external_id
  end
end
