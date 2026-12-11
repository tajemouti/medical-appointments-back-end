FactoryBot.define do
  factory :clinic do
    sequence(:name) { |n| "Partner Clinic #{n}" }
    sequence(:slug) { |n| "partner-clinic-#{n}" }
    city { 'Casablanca' }
    country { 'Morocco' }
    phone { '+212 522 00 00 00' }
    email { 'ops@healthclinic.dev' }
    address { '10 Boulevard d\'Anfa, Casablanca' }
    accent_color { '#4338CA' }
    active { true }
    translations do
      {
        en: { name:, city: 'Casablanca', country: 'Morocco' },
        fr: { name:, city: 'Casablanca', country: 'Maroc' },
        ar: { name: 'عيادة شريكة', city: 'الدار البيضاء', country: 'المغرب' }
      }
    end
  end

  factory :user do
    sequence(:username) { |n| "patient_#{n}" }
    name { Faker::Name.name }
    sequence(:email) { |n| "patient_#{n}@healthclinic.dev" }
    role { 'patient' }
    password { 'password123' }
    password_confirmation { 'password123' }
  end

  factory :doctor do
    sequence(:name) { |n| "Dr. Specialist #{n}" }
    specialization { 'Cardiology' }
    city { 'Casablanca' }
    fee { 90.0 }
    photo { '/images/doctors/doctor-cardiology.jpg' }
    image_key { 'doctor-cardiology.jpg' }
    removed { false }
    experience_years { 12 }
    bio { 'Board-certified specialist with patient-centered approach.' }
    languages { %w[English French Arabic] }
    available_days { %w[Monday Tuesday Wednesday Thursday Friday] }
    consultation_duration { 30 }
    rating { 4.8 }
    clinic_address { '42 Boulevard d\'Anfa, Casablanca' }
    latitude { 33.589886 }
    longitude { -7.603869 }
    translations do
      {
        en: { name:, specialization:, city: },
        fr: { name:, specialization: 'Cardiologie', city: },
        ar: { name: 'د. طبيب', specialization: 'طب القلب', city: 'الدار البيضاء' }
      }
    end
  end

  factory :appointment do
    user
    doctor
    date { Date.current + 2.days }
    time_slot { '10:00' }
    city { 'Casablanca' }
    status { 'confirmed' }
    visit_type { 'in_person' }
    notes { 'Routine clinical visit' }
  end

  factory :review do
    user
    doctor
    rating { 5 }
    comment { 'Very attentive doctor and clear clinical explanation.' }
  end
end
