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

ActiveRecord::Schema[7.2].define(version: 2026_04_12_000004) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "appointments", force: :cascade do |t|
    t.datetime "appointment_time"
    t.bigint "user_id", null: false
    t.bigint "doctor_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "city"
    t.date "date"
    t.string "time_slot"
    t.string "status", default: "confirmed", null: false
    t.string "visit_type", default: "in_person", null: false
    t.text "notes"
    t.bigint "clinic_id"
    t.index ["clinic_id"], name: "index_appointments_on_clinic_id"
    t.index ["doctor_id", "date", "time_slot"], name: "index_appointments_unique_active_slot", unique: true, where: "(((status)::text <> 'cancelled'::text) AND (date IS NOT NULL) AND (time_slot IS NOT NULL))"
    t.index ["doctor_id"], name: "index_appointments_on_doctor_id"
    t.index ["user_id"], name: "index_appointments_on_user_id"
  end

  create_table "clinics", force: :cascade do |t|
    t.string "name", null: false
    t.string "slug", null: false
    t.string "city"
    t.string "country"
    t.string "phone"
    t.string "email"
    t.string "address"
    t.string "api_token", null: false
    t.string "accent_color", default: "#0D9488"
    t.boolean "active", default: true, null: false
    t.jsonb "translations", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_clinics_on_active"
    t.index ["api_token"], name: "index_clinics_on_api_token", unique: true
    t.index ["slug"], name: "index_clinics_on_slug", unique: true
  end

  create_table "doctors", force: :cascade do |t|
    t.string "name"
    t.text "picture"
    t.string "speciality"
    t.string "address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "specialization"
    t.string "city"
    t.decimal "fee", precision: 8, scale: 2, default: "75.0", null: false
    t.text "photo"
    t.string "image_key"
    t.boolean "removed", default: false, null: false
    t.integer "experience_years", default: 8, null: false
    t.text "bio"
    t.jsonb "languages", default: [], null: false
    t.jsonb "available_days", default: [], null: false
    t.integer "consultation_duration", default: 30, null: false
    t.decimal "rating", precision: 3, scale: 2, default: "4.8", null: false
    t.string "clinic_address"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.jsonb "translations", default: {}, null: false
    t.bigint "clinic_id"
    t.index ["city"], name: "index_doctors_on_city"
    t.index ["clinic_id"], name: "index_doctors_on_clinic_id"
    t.index ["removed"], name: "index_doctors_on_removed"
    t.index ["specialization"], name: "index_doctors_on_specialization"
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "doctor_id", null: false
    t.integer "rating", null: false
    t.text "comment", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["doctor_id", "created_at"], name: "index_reviews_on_doctor_id_and_created_at"
    t.index ["doctor_id"], name: "index_reviews_on_doctor_id"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "username"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_digest"
    t.string "name"
    t.string "email"
    t.string "role", default: "patient", null: false
  end

  add_foreign_key "appointments", "clinics"
  add_foreign_key "appointments", "doctors"
  add_foreign_key "appointments", "users"
  add_foreign_key "doctors", "clinics"
  add_foreign_key "reviews", "doctors"
  add_foreign_key "reviews", "users"
end
