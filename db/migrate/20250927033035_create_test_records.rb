class CreateTestRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :test_records, id: :bigserial do |t|
      t.string :external_id, null: false # the <test-id>
      t.integer :available_max, null: false, default: 0

      t.timestamps
    end
    add_index :test_records, :external_id, unique: true
  end
end
