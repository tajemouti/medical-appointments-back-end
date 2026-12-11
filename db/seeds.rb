puts 'Seeding Health Clinic multi-clinic database...'

clinics_data = [
  {
    name: 'Health Clinic',
    slug: 'health-clinic',
    city: 'Casablanca',
    country: 'Morocco',
    phone: '+212 522 48 12 00',
    email: 'contact@healthclinic.dev',
    address: '42 Boulevard d\'Anfa, Racine, Casablanca',
    accent_color: '#0D9488',
    active: true,
    translations: {
      en: { name: 'Health Clinic', city: 'Casablanca', country: 'Morocco' },
      fr: { name: 'Health Clinic', city: 'Casablanca', country: 'Maroc' },
      ar: { name: 'Health Clinic', city: 'الدار البيضاء', country: 'المغرب' }
    }
  },
  {
    name: 'Atlas Care Clinic',
    slug: 'atlas-care',
    city: 'Casablanca',
    country: 'Morocco',
    phone: '+212 522 94 31 10',
    email: 'desk@atlascare.dev',
    address: '108 Boulevard Zerktouni, Maarif, Casablanca',
    accent_color: '#4338CA',
    active: true,
    translations: {
      en: { name: 'Atlas Care Clinic', city: 'Casablanca', country: 'Morocco' },
      fr: { name: 'Clinique Atlas Care', city: 'Casablanca', country: 'Maroc' },
      ar: { name: 'عيادة أطلس كير', city: 'الدار البيضاء', country: 'المغرب' }
    }
  },
  {
    name: 'Medina Heart Center',
    slug: 'medina-heart',
    city: 'Rabat',
    country: 'Morocco',
    phone: '+212 537 68 20 45',
    email: 'care@medinaheart.dev',
    address: '27 Avenue Fal Ould Oumeir, Agdal, Rabat',
    accent_color: '#0284C7',
    active: true,
    translations: {
      en: { name: 'Medina Heart Center', city: 'Rabat', country: 'Morocco' },
      fr: { name: 'Centre Médina Cœur', city: 'Rabat', country: 'Maroc' },
      ar: { name: 'مركز المدينة للقلب', city: 'الرباط', country: 'المغرب' }
    }
  }
]

clinics_by_slug = clinics_data.each_with_object({}) do |attrs, acc|
  clinic = Clinic.find_or_initialize_by(slug: attrs[:slug])
  clinic.assign_attributes(attrs)
  clinic.save!
  acc[clinic.slug] = clinic
end

primary_clinic = clinics_by_slug['health-clinic']
atlas_clinic = clinics_by_slug['atlas-care']
medina_clinic = clinics_by_slug['medina-heart']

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
  },
  {
    name: 'Dr. Hicham El Fassi',
    specialization: 'Endocrinology',
    city: 'Fes',
    fee: 90.0,
    image_key: 'doctor-endocrinology.jpg',
    photo: '/images/doctors/doctor-endocrinology.jpg',
    experience_years: 14,
    consultation_duration: 30,
    rating: 4.9,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Friday],
    clinic_address: '33 Avenue Hassan II, Ville Nouvelle, Fes',
    latitude: 34.033126,
    longitude: -5.000280,
    bio: 'Endocrinologist focused on Type 2 diabetes care, thyroid disorders, hormonal balance, and metabolic health.',
    translations: {
      en: {
        name: 'Dr. Hicham El Fassi',
        specialization: 'Endocrinology',
        city: 'Fes',
        clinic_address: '33 Avenue Hassan II, Ville Nouvelle, Fes',
        bio: 'Endocrinologist focused on Type 2 diabetes care, thyroid disorders, hormonal balance, and metabolic health.'
      },
      fr: {
        name: 'Dr Hicham El Fassi',
        specialization: 'Endocrinologie',
        city: 'Fès',
        clinic_address: '33 Avenue Hassan II, Ville Nouvelle, Fès',
        bio: 'Endocrinologue spécialisé dans le diabète de type 2, les troubles thyroïdiens et l\'équilibre hormonal.'
      },
      ar: {
        name: 'د. هشام الفاسي',
        specialization: 'طب الغدد الصماء',
        city: 'فاس',
        clinic_address: '33 شارع الحسن الثاني، المدينة الجديدة، فاس',
        bio: 'أخصائي غدد صماء متخصص في علاج السكري واضطرابات الغدة الدرقية والتوازن الهرموني.'
      }
    }
  },
  {
    name: 'Dr. Amina Bouzid',
    specialization: 'Pulmonology',
    city: 'Agadir',
    fee: 85.0,
    image_key: 'doctor-pulmonology.jpg',
    photo: '/images/doctors/doctor-pulmonology.jpg',
    experience_years: 11,
    consultation_duration: 30,
    rating: 4.8,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Thursday Friday Saturday],
    clinic_address: '19 Avenue du Prince Moulay Abdellah, Agadir',
    latitude: 30.427755,
    longitude: -9.598107,
    bio: 'Respiratory specialist dedicated to asthma management, spirometry testing, sleep apnea, and chronic cough care.',
    translations: {
      en: {
        name: 'Dr. Amina Bouzid',
        specialization: 'Pulmonology',
        city: 'Agadir',
        clinic_address: '19 Avenue du Prince Moulay Abdellah, Agadir',
        bio: 'Respiratory specialist dedicated to asthma management, spirometry testing, sleep apnea, and chronic cough care.'
      },
      fr: {
        name: 'Dre Amina Bouzid',
        specialization: 'Pneumologie',
        city: 'Agadir',
        clinic_address: '19 Avenue du Prince Moulay Abdellah, Agadir',
        bio: 'Pneumologue dédiée à la prise en charge de l\'asthme, à la spirométrie et aux troubles respiratoires.'
      },
      ar: {
        name: 'د. أمينة بوزيد',
        specialization: 'طب الرئة والتنفس',
        city: 'أكادير',
        clinic_address: '19 شارع الأمير مولاي عبد الله، أكادير',
        bio: 'طبيبة أمراض صدرية متخصصة في علاج الربو وفحوصات وظائف التنفس وانقطاع النفس أثناء النوم.'
      }
    }
  },
  {
    name: 'Dr. Rachid Benjelloun',
    specialization: 'ENT / Otolaryngology',
    city: 'Oujda',
    fee: 80.0,
    image_key: 'doctor-ent.jpg',
    photo: '/images/doctors/doctor-ent.jpg',
    experience_years: 13,
    consultation_duration: 30,
    rating: 4.8,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Friday],
    clinic_address: '44 Boulevard Mohammed Derfoufi, Oujda',
    latitude: 34.681389,
    longitude: -1.908583,
    bio: 'ENT surgeon treating sinusitis, hearing loss, vertigo, pediatric ear care, and voice disorders.',
    translations: {
      en: {
        name: 'Dr. Rachid Benjelloun',
        specialization: 'ENT / Otolaryngology',
        city: 'Oujda',
        clinic_address: '44 Boulevard Mohammed Derfoufi, Oujda',
        bio: 'ENT surgeon treating sinusitis, hearing loss, vertigo, pediatric ear care, and voice disorders.'
      },
      fr: {
        name: 'Dr Rachid Benjelloun',
        specialization: 'ORL',
        city: 'Oujda',
        clinic_address: '44 Boulevard Mohammed Derfoufi, Oujda',
        bio: 'Spécialiste ORL traitant sinusites, troubles de l\'audition, vertiges et affections de la gorge.'
      },
      ar: {
        name: 'د. رشيد بنجلون',
        specialization: 'أنف وأذن وحنجرة',
        city: 'وجدة',
        clinic_address: '44 شارع محمد الدرفوفي، وجدة',
        bio: 'أخصائي أنف وأذن وحنجرة يعالج التهابات الجيوب الأنفية وضعف السمع والدوار واضطرابات الصوت.'
      }
    }
  },
  {
    name: 'Dr. Sophie Mercier',
    specialization: 'Psychiatry',
    city: 'Lyon',
    fee: 115.0,
    image_key: 'doctor-psychiatry.jpg',
    photo: '/images/doctors/doctor-psychiatry.jpg',
    experience_years: 12,
    consultation_duration: 45,
    rating: 4.9,
    languages: %w[French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Friday],
    clinic_address: '28 Rue de la République, 69002 Lyon',
    latitude: 45.764043,
    longitude: 4.835659,
    bio: 'Compassionate psychiatrist supporting patients with anxiety, burnout recovery, sleep therapy, and holistic mental health.',
    translations: {
      en: {
        name: 'Dr. Sophie Mercier',
        specialization: 'Psychiatry',
        city: 'Lyon',
        clinic_address: '28 Rue de la République, 69002 Lyon',
        bio: 'Compassionate psychiatrist supporting patients with anxiety, burnout recovery, sleep therapy, and holistic mental health.'
      },
      fr: {
        name: 'Dre Sophie Mercier',
        specialization: 'Psychiatrie',
        city: 'Lyon',
        clinic_address: '28 Rue de la République, 69002 Lyon',
        bio: 'Psychiatre bienveillante accompagnant l\'anxiété, l\'épuisement professionnel et les troubles du sommeil.'
      },
      ar: {
        name: 'د. صوفي ميرسييه',
        specialization: 'الطب النفسي',
        city: 'ليون',
        clinic_address: '28 شارع الجمهورية، 69002 ليون',
        bio: 'طبيبة نفسية متخصصة في علاج القلق والإرهاق النفسي واضطرابات النوم ودعم الصحة النفسية الشاملة.'
      }
    }
  },
  {
    name: 'Dr. Laila Kettani',
    specialization: 'Gynecology & Obstetrics',
    city: 'Kenitra',
    fee: 90.0,
    image_key: 'doctor-gynecology.jpg',
    photo: '/images/doctors/doctor-gynecology.jpg',
    experience_years: 15,
    consultation_duration: 30,
    rating: 4.9,
    languages: %w[Arabic French English],
    available_days: %w[Monday Tuesday Wednesday Thursday Saturday],
    clinic_address: '16 Avenue Mohammed Diouri, Kenitra',
    latitude: 34.261012,
    longitude: -6.580201,
    bio: 'OB-GYN specialist providing prenatal follow-up, preventive women\'s health, ultrasound diagnostics, and fertility counseling.',
    translations: {
      en: {
        name: 'Dr. Laila Kettani',
        specialization: 'Gynecology & Obstetrics',
        city: 'Kenitra',
        clinic_address: '16 Avenue Mohammed Diouri, Kenitra',
        bio: 'OB-GYN specialist providing prenatal follow-up, preventive women\'s health, ultrasound diagnostics, and fertility counseling.'
      },
      fr: {
        name: 'Dre Laila Kettani',
        specialization: 'Gynécologie-Obstétrique',
        city: 'Kénitra',
        clinic_address: '16 Avenue Mohammed Diouri, Kénitra',
        bio: 'Gynécologue-obstétricienne assurant le suivi prénatal, la prévention féminine et l\'échographie.'
      },
      ar: {
        name: 'د. ليلى الكتاني',
        specialization: 'طب النساء والتوليد',
        city: 'القنيطرة',
        clinic_address: '16 شارع محمد الديوري، القنيطرة',
        bio: 'أخصائية طب النساء والتوليد تقدم متابعة الحمل والرعاية الوقائية للمرأة والتشخيص بالموجات فوق الصوتية.'
      }
    }
  },
  {
    name: 'Dr. Daniel Patel',
    specialization: 'Rheumatology',
    city: 'Toronto',
    fee: 130.0,
    image_key: 'doctor-rheumatology.jpg',
    photo: '/images/doctors/doctor-rheumatology.jpg',
    experience_years: 17,
    consultation_duration: 40,
    rating: 4.8,
    languages: %w[English French],
    available_days: %w[Monday Tuesday Wednesday Friday],
    clinic_address: '215 Bay Street, Suite 400, Toronto, ON',
    latitude: 43.653226,
    longitude: -79.383184,
    bio: 'Rheumatologist specializing in inflammatory arthritis, autoimmune joint disorders, osteoporosis, and mobility preservation.',
    translations: {
      en: {
        name: 'Dr. Daniel Patel',
        specialization: 'Rheumatology',
        city: 'Toronto',
        clinic_address: '215 Bay Street, Suite 400, Toronto, ON',
        bio: 'Rheumatologist specializing in inflammatory arthritis, autoimmune joint disorders, osteoporosis, and mobility preservation.'
      },
      fr: {
        name: 'Dr Daniel Patel',
        specialization: 'Rhumatologie',
        city: 'Toronto',
        clinic_address: '215 Bay Street, Suite 400, Toronto, ON',
        bio: 'Rhumatologue spécialisé dans l\'arthrite inflammatoire, les maladies auto-immunes et l\'ostéoporose.'
      },
      ar: {
        name: 'د. دانيال باتيل',
        specialization: 'أمراض المفاصل والروماتيزم',
        city: 'تورونتو',
        clinic_address: '215 شارع باي، جناح 400، تورونتو',
        bio: 'أخصائي روماتيزم متخصص في التهاب المفاصل المناعي وهشاشة العظام والحفاظ على مرونة الحركة.'
      }
    }
  }
]

seeded_doctors = doctors_data.each_with_index.map do |attrs, idx|
  assigned_clinic = if idx < 8
                      primary_clinic
                    elsif idx < 11
                      atlas_clinic
                    else
                      medina_clinic
                    end

  doctor = Doctor.find_or_initialize_by(name: attrs[:name])
  doctor.assign_attributes(attrs.merge(removed: false, clinic: assigned_clinic))
  doctor.save!
  doctor
end

# Backfill any legacy doctors without a clinic
Doctor.where(clinic_id: nil).update_all(clinic_id: primary_clinic.id)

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
  },
  {
    user: reviewer_two,
    doctor: seeded_doctors[8],
    date: Date.current + 2.days,
    time_slot: '09:30',
    city: seeded_doctors[8].city,
    status: 'confirmed',
    visit_type: 'in_person',
    notes: 'Quarterly HbA1c and thyroid hormone follow-up.'
  },
  {
    user: reviewer_two,
    doctor: seeded_doctors[11],
    date: Date.current - 2.days,
    time_slot: '11:30',
    city: seeded_doctors[11].city,
    status: 'completed',
    visit_type: 'telehealth',
    notes: 'Stress management and sleep hygiene consultation.'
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

  Appointment.create!(res_attrs.merge(clinic: res_attrs[:doctor].clinic))
end

# Backfill any legacy appointments without a clinic
Appointment.where(clinic_id: nil).includes(:doctor).find_each do |appt|
  appt.update_column(:clinic_id, appt.doctor&.clinic_id || primary_clinic.id)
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

puts "Seeded #{Clinic.count} clinics, #{User.count} users, #{Doctor.count} doctors, #{Appointment.count} appointments, #{Review.count} reviews."
