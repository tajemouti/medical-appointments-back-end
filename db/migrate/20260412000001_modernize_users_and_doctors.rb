class ModernizeUsersAndDoctors < ActiveRecord::Migration[7.2]
  def change
    change_table :users, bulk: true do |t|
      t.string :name
      t.string :email
      t.string :role, default: 'patient', null: false
    end

    change_table :doctors, bulk: true do |t|
      t.string :specialization
      t.string :city
      t.decimal :fee, precision: 8, scale: 2, default: 75.0, null: false
      t.string :photo
      t.string :image_key
      t.boolean :removed, default: false, null: false
      t.integer :experience_years, default: 8, null: false
      t.text :bio
      t.jsonb :languages, default: [], null: false
      t.jsonb :available_days, default: [], null: false
      t.integer :consultation_duration, default: 30, null: false
      t.decimal :rating, precision: 3, scale: 2, default: 4.8, null: false
      t.string :clinic_address
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.jsonb :translations, default: {}, null: false
    end

    add_index :doctors, :removed
    add_index :doctors, :specialization
    add_index :doctors, :city
  end
end
