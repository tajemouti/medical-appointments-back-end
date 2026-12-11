class CreateClinicsAndAddClinicReferences < ActiveRecord::Migration[7.2]
  def change
    create_table :clinics do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :city
      t.string :country
      t.string :phone
      t.string :email
      t.string :address
      t.string :api_token, null: false
      t.string :accent_color, default: '#0D9488'
      t.boolean :active, default: true, null: false
      t.jsonb :translations, default: {}, null: false
      t.timestamps
    end

    add_index :clinics, :slug, unique: true
    add_index :clinics, :api_token, unique: true
    add_index :clinics, :active

    add_reference :doctors, :clinic, foreign_key: true, index: true
    add_reference :appointments, :clinic, foreign_key: true, index: true
  end
end
