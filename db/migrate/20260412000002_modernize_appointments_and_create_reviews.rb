class ModernizeAppointmentsAndCreateReviews < ActiveRecord::Migration[7.2]
  def change
    change_table :appointments, bulk: true do |t|
      t.date :date
      t.string :time_slot
      t.string :status, default: 'confirmed', null: false
      t.string :visit_type, default: 'in_person', null: false
      t.text :notes
    end

    add_index :appointments,
              %i[doctor_id date time_slot],
              unique: true,
              where: "status <> 'cancelled' AND date IS NOT NULL AND time_slot IS NOT NULL",
              name: 'index_appointments_unique_active_slot'

    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :doctor, null: false, foreign_key: true
      t.integer :rating, null: false
      t.text :comment, null: false
      t.timestamps
    end

    add_index :reviews, %i[doctor_id created_at]
  end
end
