# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_09_27_033221) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "submissions", force: :cascade do |t|
    t.string "student_number", null: false
    t.string "test_external_id", null: false
    t.integer "obtained", null: false
    t.integer "available", null: false
    t.datetime "scanned_on", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "test_records", force: :cascade do |t|
    t.string "external_id", null: false
    t.integer "available_max", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_test_records_on_external_id", unique: true
  end

  add_foreign_key "submissions", "test_records", column: "test_external_id", primary_key: "external_id"
end
