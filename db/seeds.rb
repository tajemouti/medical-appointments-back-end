puts 'Seeding Health Clinic database...'

demo_patient = User.find_or_initialize_by(username: 'demo_patient')
demo_patient.assign_attributes(
  name: 'Samira El Amrani',
  email: 'demo@healthclinic.dev',
  role: 'patient',
  password: 'password123',
  password_confirmation: 'password123'
)
demo_patient.save!

clinic_admin = User.find_or_initialize_by(username: 'clinic_admin')
clinic_admin.assign_attributes(
  name: 'Dr. Karim Mansouri',
  email: 'admin@healthclinic.dev',
  role: 'admin',
  password: 'password123',
  password_confirmation: 'password123'
)
clinic_admin.save!

reviewer_two = User.find_or_initialize_by(username: 'adam_bennani')
reviewer_two.assign_attributes(
  name: 'Adam Bennani',
  email: 'adam@healthclinic.dev',
  role: 'patient',
  password: 'password123',
  password_confirmation: 'password123'
)
reviewer_two.save!

doctors_data = [
  {
    name: 'Dr. Nadia Benali',
    specialization: 'Cardiology',
    city: 'Casablanca',
    fee: 95.0,
    image_key: 'doctor-cardiology.jpg',
    photo: '/images/doctors/doctor-cardiology.jpg',
    experience_years: 14,
    consultation_duration: 30,
    rating: 4.9,
    languages: %w[English French Arabic],
    available_days: %w[Monday Tuesday Wednesday Thursday Friday],
    clinic_address: '42 Boulevard d\'Anfa, Racine, Casablanca',
    latitude: 33.589886,
    longitude: -7.603869,
    bio: 'Interventional cardiologist specializing in preventive heart care, hypertension management, and echocardiography.',
    translations: {
      en: {
        name: 'Dr. Nadia Benali',
        specialization: 'Cardiology',
        city: 'Casablanca',
        clinic_address: '42 Boulevard d\'Anfa, Racine, Casablanca',
        bio: 'Interventional cardiologist specializing in preventive heart care, hypertension management, and echocardiography.'
      },
      fr: {
        name: 'Dre Nadia Benali',
        specialization: 'Cardiologie',
        city: 'Casablanca',
        clinic_address: '42 Boulevard d\'Anfa, Racine, Casablanca',
        bio: 'Cardiologue interventionnelle spécialisée en prévention cardiovasculaire, hypertension et échocardiographie.'
      },
      ar: {
        name: 'د. نادية بنعلي',
        specialization: 'طب القلب',
        city: 'الدار البيضاء',
        clinic_address: '42 شارع أنفا، راسين، الدار البيضاء',
        bio: 'طبيبة قلب تدخلية متخصصة في الوقاية القلبية وعلاج ارتفاع ضغط الدم وتخطيط صدى القلب.'
      }
    }
  },
  {
    name: 'Dr. Camille Laurent',
    specialization: 'Dermatology',
    city: 'Paris',
    fee: 110.0,
    image_key: 'doctor-dermatology.jpg',
    photo: '/images/doctors/doctor-dermatology.jpg',
    experience_years: 11,
    consultation_duration: 30,
    rating: 4.8,
    languages: %w[French English],
    available_days: %w[Monday Tuesday Thursday Friday],
    clinic_address: '18 Rue de Rivoli, 75004 Paris',
    latitude: 48.856614,
    longitude: 2.352222,
    bio: 'Board-certified dermatologist focused on clinical dermatology, eczema therapy, dermoscopy, and skin health.',
    translations: {
      en: {
        name: 'Dr. Camille Laurent',
        specialization: 'Dermatology',
        city: 'Paris',
        clinic_address: '18 Rue de Rivoli, 75004 Paris',
        bio: 'Board-certified dermatologist focused on clinical dermatology, eczema therapy, dermoscopy, and skin health.'
      },
      fr: {
        name: 'Dre Camille Laurent',
        specialization: 'Dermatologie',
        city: 'Paris',
        clinic_address: '18 Rue de Rivoli, 75004 Paris',
        bio: 'Dermatologue certifiée dédiée à la dermatologie clinique, au traitement de l\'eczéma et à la dermoscopie.'
      },
      ar: {
        name: 'د. كاميل لوران',
        specialization: 'طب الجلدية',
        city: 'باريس',
        clinic_address: '18 شارع دي ريفولي، 75004 باريس',
        bio: 'أخصائية أمراض جلدية معتمدة تركز على علاج الإكزيما والفحص الجلدي وصحة البشرة.'
      }
    }
  },
  {
    name: 'Dr. Youssef Tazi',
    specialization: 'Pediatrics',
    city: 'Rabat',
    fee: 70.0,
    image_key: 'doctor-pediatrics.jpg',
    photo: '/images/doctors/doctor-pediatrics.jpg',
    experience_years: 12,
    consultation_duration: 30,
    rating: 4.9,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Saturday],
    clinic_address: '27 Avenue Fal Ould Oumeir, Agdal, Rabat',
    latitude: 34.020882,
    longitude: -6.841650,
    bio: 'Compassionate pediatrician providing newborn care, developmental milestones tracking, and childhood immunizations.',
    translations: {
      en: {
        name: 'Dr. Youssef Tazi',
        specialization: 'Pediatrics',
        city: 'Rabat',
        clinic_address: '27 Avenue Fal Ould Oumeir, Agdal, Rabat',
        bio: 'Compassionate pediatrician providing newborn care, developmental milestones tracking, and childhood immunizations.'
      },
      fr: {
        name: 'Dr Youssef Tazi',
        specialization: 'Pédiatrie',
        city: 'Rabat',
        clinic_address: '27 Avenue Fal Ould Oumeir, Agdal, Rabat',
        bio: 'Pédiatre attentif assurant le suivi des nourrissons, le développement infantile et les vaccinations.'
      },
      ar: {
        name: 'د. يوسف التازي',
        specialization: 'طب الأطفال',
        city: 'الرباط',
        clinic_address: '27 شارع فال ولد عمير، أكدال، الرباط',
        bio: 'طبيب أطفال متمرس يقدم رعاية حديثي الولادة ومتابعة النمو وتطعيمات الطفولة.'
      }
    }
  },
  {
    name: 'Dr. Marc Tremblay',
    specialization: 'Neurology',
    city: 'Montreal',
    fee: 135.0,
    image_key: 'doctor-neurology.jpg',
    photo: '/images/doctors/doctor-neurology.jpg',
    experience_years: 16,
    consultation_duration: 45,
    rating: 4.9,
    languages: %w[English French],
    available_days: %w[Monday Wednesday Thursday Friday],
    clinic_address: '1050 Rue Sherbrooke Ouest, Montréal, QC',
    latitude: 45.501689,
    longitude: -73.567256,
    bio: 'Clinical neurologist specializing in migraine therapy, sleep disorders, peripheral neuropathy, and memory health.',
    translations: {
      en: {
        name: 'Dr. Marc Tremblay',
        specialization: 'Neurology',
        city: 'Montreal',
        clinic_address: '1050 Rue Sherbrooke Ouest, Montréal, QC',
        bio: 'Clinical neurologist specializing in migraine therapy, sleep disorders, peripheral neuropathy, and memory health.'
      },
      fr: {
        name: 'Dr Marc Tremblay',
        specialization: 'Neurologie',
        city: 'Montréal',
        clinic_address: '1050 Rue Sherbrooke Ouest, Montréal, QC',
        bio: 'Neurologue clinicien spécialisé dans les migraines, les troubles du sommeil et la santé cognitive.'
      },
      ar: {
        name: 'د. مارك تريمبلي',
        specialization: 'طب الأعصاب',
        city: 'مونتريال',
        clinic_address: '1050 شارع شيربروك الغربي، مونتريال',
        bio: 'أخصائي أعصاب سريري متخصص في علاج الصداع النصفي واضطرابات النوم وصحة الذاكرة.'
      }
    }
  },
  {
    name: 'Dr. Omar Chraibi',
    specialization: 'Orthopedics',
    city: 'Tangier',
    fee: 90.0,
    image_key: 'doctor-orthopedics.jpg',
    photo: '/images/doctors/doctor-orthopedics.jpg',
    experience_years: 15,
    consultation_duration: 30,
    rating: 4.7,
    languages: %w[Arabic French English Spanish],
    available_days: %w[Monday Tuesday Wednesday Friday],
    clinic_address: '14 Boulevard Mohammed VI, Malabata, Tangier',
    latitude: 35.759465,
    longitude: -5.833954,
    bio: 'Orthopedic specialist in sports injuries, joint preservation, arthroscopy, and post-operative rehabilitation.',
    translations: {
      en: {
        name: 'Dr. Omar Chraibi',
        specialization: 'Orthopedics',
        city: 'Tangier',
        clinic_address: '14 Boulevard Mohammed VI, Malabata, Tangier',
        bio: 'Orthopedic specialist in sports injuries, joint preservation, arthroscopy, and post-operative rehabilitation.'
      },
      fr: {
        name: 'Dr Omar Chraibi',
        specialization: 'Orthopédie',
        city: 'Tanger',
        clinic_address: '14 Boulevard Mohammed VI, Malabata, Tanger',
        bio: 'Spécialiste en orthopédie, traumatologie sportive, préservation articulaire et rééducation.'
      },
      ar: {
        name: 'د. عمر الشرايبي',
        specialization: 'جراحة العظام',
        city: 'طنجة',
        clinic_address: '14 شارع محمد السادس، مالاباطا، طنجة',
        bio: 'أخصائي جراحة العظام وإصابات الملاعب والحفاظ على المفاصل وإعادة التأهيل.'
      }
    }
  },
  {
    name: 'Dr. Salma Idrissi',
    specialization: 'Ophthalmology',
    city: 'Marrakech',
    fee: 85.0,
    image_key: 'doctor-ophthalmology.jpg',
    photo: '/images/doctors/doctor-ophthalmology.jpg',
    experience_years: 10,
    consultation_duration: 30,
    rating: 4.8,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Friday],
    clinic_address: '65 Avenue Mohammed V, Guéliz, Marrakech',
    latitude: 31.629472,
    longitude: -7.981084,
    bio: 'Ophthalmologist offering comprehensive eye exams, refractive care, glaucoma screening, and retinal imaging.',
    translations: {
      en: {
        name: 'Dr. Salma Idrissi',
        specialization: 'Ophthalmology',
        city: 'Marrakech',
        clinic_address: '65 Avenue Mohammed V, Guéliz, Marrakech',
        bio: 'Ophthalmologist offering comprehensive eye exams, refractive care, glaucoma screening, and retinal imaging.'
      },
      fr: {
        name: 'Dre Salma Idrissi',
        specialization: 'Ophtalmologie',
        city: 'Marrakech',
        clinic_address: '65 Avenue Mohammed V, Guéliz, Marrakech',
        bio: 'Ophtalmologue proposant des bilans visuels complets, dépistage du glaucome et imagerie rétinienne.'
      },
      ar: {
        name: 'د. سلمى الإدريسي',
        specialization: 'طب العيون',
        city: 'مراكش',
        clinic_address: '65 شارع محمد الخامس، جليز، مراكش',
        bio: 'طبيبة عيون تقدم فحوصات شاملة للنظر وفحص الجلوكوما وتصوير الشبكية.'
      }
    }
  },
  {
    name: 'Dr. Claire Moreau',
    specialization: 'General Medicine',
    city: 'Paris',
    fee: 65.0,
    image_key: 'doctor-general.jpg',
    photo: '/images/doctors/doctor-general.jpg',
    experience_years: 9,
    consultation_duration: 30,
    rating: 4.9,
    languages: %w[French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Friday],
    clinic_address: '52 Avenue des Champs-Élysées, 75008 Paris',
    latitude: 48.869868,
    longitude: 2.308944,
    bio: 'Primary care physician delivering preventive checkups, chronic condition coordination, and telehealth consultations.',
    translations: {
      en: {
        name: 'Dr. Claire Moreau',
        specialization: 'General Medicine',
        city: 'Paris',
        clinic_address: '52 Avenue des Champs-Élysées, 75008 Paris',
        bio: 'Primary care physician delivering preventive checkups, chronic condition coordination, and telehealth consultations.'
      },
      fr: {
        name: 'Dre Claire Moreau',
        specialization: 'Médecine Générale',
        city: 'Paris',
        clinic_address: '52 Avenue des Champs-Élysées, 75008 Paris',
        bio: 'Médecin généraliste assurant bilans préventifs, suivi des maladies chroniques et téléconsultations.'
      },
      ar: {
        name: 'د. كلير مورو',
        specialization: 'الطب العام',
        city: 'باريس',
        clinic_address: '52 شارع الشانزليزيه، 75008 باريس',
        bio: 'طبيبة رعاية أولية تقدم الفحوصات الوقائية ومتابعة الأمراض المزمنة والاستشارات عن بُعد.'
      }
    }
  },
  {
    name: 'Dr. Mehdi Berrada',
    specialization: 'Dental Care',
    city: 'Casablanca',
    fee: 80.0,
    image_key: 'doctor-dental.jpg',
    photo: '/images/doctors/doctor-dental.jpg',
    experience_years: 13,
    consultation_duration: 30,
    rating: 4.8,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Saturday],
    clinic_address: '108 Boulevard Zerktouni, Maarif, Casablanca',
    latitude: 33.573110,
    longitude: -7.589843,
    bio: 'Restorative and preventive dental surgeon skilled in gentle digital dentistry, aligners, and periodontal care.',
    translations: {
      en: {
        name: 'Dr. Mehdi Berrada',
        specialization: 'Dental Care',
        city: 'Casablanca',
        clinic_address: '108 Boulevard Zerktouni, Maarif, Casablanca',
        bio: 'Restorative and preventive dental surgeon skilled in gentle digital dentistry, aligners, and periodontal care.'
      },
      fr: {
        name: 'Dr Mehdi Berrada',
        specialization: 'Soins Dentaires',
        city: 'Casablanca',
        clinic_address: '108 Boulevard Zerktouni, Maarif, Casablanca',
        bio: 'Chirurgien-dentiste spécialisé en dentisterie numérique douce, aligneurs et soins parodontaux.'
      },
      ar: {
        name: 'د. مهدي برادة',
        specialization: 'طب الأسنان',
        city: 'الدار البيضاء',
        clinic_address: '108 شارع الزرقطوني، المعاريف، الدار البيضاء',
        bio: 'جراح أسنان متخصص في طب الأسنان الرقمي وتقويم الأسنان الشفاف وعلاج اللثة.'
      }
    }
  }
]

seeded_doctors = doctors_data.map do |attrs|
  doctor = Doctor.find_or_initialize_by(name: attrs[:name])
  doctor.assign_attributes(attrs.merge(removed: false))
  doctor.save!
  doctor
end

# Seed sample reservations idempotently
sample_reservations = [
  {
    user: demo_patient,
    doctor: seeded_doctors[0],
    date: Date.current + 3.days,
    time_slot: '10:00',
    city: seeded_doctors[0].city,
    status: 'confirmed',
    visit_type: 'in_person',
    notes: 'Annual preventive cardiac checkup and ECG review.'
  },
  {
    user: demo_patient,
    doctor: seeded_doctors[6],
    date: Date.current + 6.days,
    time_slot: '14:30',
    city: seeded_doctors[6].city,
    status: 'confirmed',
    visit_type: 'telehealth',
    notes: 'Follow-up lab results discussion via video consultation.'
  },
  {
    user: demo_patient,
    doctor: seeded_doctors[1],
    date: Date.current - 12.days,
    time_slot: '11:00',
    city: seeded_doctors[1].city,
    status: 'completed',
    visit_type: 'in_person',
    notes: 'Seasonal skin allergy evaluation.'
  },
  {
    user: demo_patient,
    doctor: seeded_doctors[3],
    date: Date.current - 4.days,
    time_slot: '15:00',
    city: seeded_doctors[3].city,
    status: 'cancelled',
    visit_type: 'telehealth',
    notes: 'Rescheduled due to travel conflict.'
  }
]

sample_reservations.each do |res_attrs|
  existing = Appointment.find_by(
    user: res_attrs[:user],
    doctor: res_attrs[:doctor],
    date: res_attrs[:date],
    time_slot: res_attrs[:time_slot]
  )
  next if existing

  Appointment.create!(res_attrs)
end

# Seed verified patient reviews idempotently
review_templates = [
  [5, 'Warm, attentive, and took time to explain every step of the treatment plan clearly.'],
  [5, 'Punctual appointment, modern clinic, and reassuring clinical expertise.'],
  [4, 'Very thorough consultation and helpful follow-up instructions.']
]

seeded_doctors.each_with_index do |doctor, idx|
  next if doctor.reviews.exists?

  primary_rating, primary_comment = review_templates[idx % review_templates.length]
  Review.create!(user: demo_patient, doctor:, rating: primary_rating, comment: primary_comment)
  Review.create!(
    user: reviewer_two,
    doctor:,
    rating: idx.even? ? 5 : 4,
    comment: 'Seamless booking experience and clear communication throughout the visit.'
  )
end

puts "Seeded #{User.count} users, #{Doctor.count} doctors, #{Appointment.count} appointments, #{Review.count} reviews."
