class ChangeDoctorPhotoToText < ActiveRecord::Migration[7.2]
  def up
    change_column :doctors, :photo, :text
    change_column :doctors, :picture, :text
  end

  def down
    change_column :doctors, :photo, :string
    change_column :doctors, :picture, :string
  end
end
