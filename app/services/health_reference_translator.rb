require 'net/http'
require 'json'
require 'uri'

class HealthReferenceTranslator
  QUERY_MAP = {
    # Medications (Arabic & French -> English)
    'إيبوبروفين' => 'ibuprofen',
    'ايبوبروفين' => 'ibuprofen',
    'ibuprofène' => 'ibuprofen',
    'باراسيتامول' => 'acetaminophen',
    'أسيتامينوفين' => 'acetaminophen',
    'اسيتامينوفين' => 'acetaminophen',
    'paracétamol' => 'acetaminophen',
    'acétaminophène' => 'acetaminophen',
    'paracetamol' => 'acetaminophen',
    'أموكسيسيلين' => 'amoxicillin',
    'اموكسيسيلين' => 'amoxicillin',
    'amoxicilline' => 'amoxicillin',
    'لوراتادين' => 'loratadine',
    'لوراتيدين' => 'loratadine',
    'ميتفورمين' => 'metformin',
    'metformine' => 'metformin',
    'أوميبرازول' => 'omeprazole',
    'اوميبرازول' => 'omeprazole',
    'oméprazole' => 'omeprazole',
    'أسبرين' => 'aspirin',
    'اسبرين' => 'aspirin',
    'aspirine' => 'aspirin',
    'أتورفاستاتين' => 'atorvastatin',
    'atorvastatine' => 'atorvastatin',
    # Conditions (Arabic & French -> English)
    'الصداع النصفي' => 'migraine',
    'صداع نصفي' => 'migraine',
    'الشقيقة' => 'migraine',
    'الشقيقة (الصداع النصفي)' => 'migraine',
    'الربو' => 'asthma',
    'asthme' => 'asthma',
    'السكري' => 'diabetes',
    'داء السكري' => 'diabetes',
    'السكري من النوع الثاني' => 'diabetes',
    'diabète' => 'diabetes',
    'diabète de type 2' => 'diabetes',
    'ارتفاع ضغط الدم' => 'hypertension',
    'ضغط الدم' => 'hypertension',
    'hypertension artérielle' => 'hypertension',
    'الحساسية' => 'allergy',
    'التهاب الأنف التحسسي' => 'allergy',
    'allergie' => 'allergy',
    'rhinite allergique' => 'allergy',
    'فقر الدم' => 'anemia',
    'anémie' => 'anemia',
    'الإكزيما' => 'eczema',
    'اكزيما' => 'eczema',
    'eczéma' => 'eczema',
    'خشونة المفاصل' => 'osteoarthritis',
    'arthrose' => 'osteoarthritis'
  }.freeze

  CURATED_MEDS = {
    'ibuprofen' => {
      'en' => {
        brand_name: 'Advil / Motrin (Ibuprofen)',
        generic_name: 'Ibuprofen',
        manufacturer: 'Haleon / FDA Reference',
        purpose: 'Nonsteroidal anti-inflammatory drug (NSAID) used to reduce fever and relieve mild to moderate pain.',
        dosage: 'Adults: 200 mg to 400 mg every 4 to 6 hours as needed; do not exceed 1,200 mg/day OTC unless directed.',
        warnings: 'May cause stomach irritation or bleeding; avoid in late pregnancy and consult a clinician if taking blood thinners.'
      },
      'fr' => {
        brand_name: 'Advil / Nurofen (Ibuprofène)',
        generic_name: 'Ibuprofène',
        manufacturer: 'Haleon / Référence OpenFDA',
        purpose: 'Anti-inflammatoire non stéroïdien (AINS) utilisé pour réduire la fièvre et soulager les douleurs légères à modérées.',
        dosage: 'Adultes : 200 mg à 400 mg toutes les 4 à 6 heures si besoin ; ne pas dépasser 1 200 mg/jour sans avis médical.',
        warnings: 'Peut provoquer des troubles gastriques ou saignements ; éviter en fin de grossesse et consulter un médecin en cas d\'anticoagulants.'
      },
      'ar' => {
        brand_name: 'أدفيل / بروفين (إيبوبروفين)',
        generic_name: 'إيبوبروفين',
        manufacturer: 'مرجع OpenFDA الطبي',
        purpose: 'دواء مضاد للالتهاب غير ستيرويدي يُستخدم لخفض الحرارة وتخفيف الآلام الخفيفة إلى المتوسطة مثل الصداع وآلام العضلات والمفاصل.',
        dosage: 'للبالغين: 200 إلى 400 ملغ كل 4 إلى 6 ساعات عند الحاجة؛ لا تتجاوز 1200 ملغ يومياً دون إشراف طبي.',
        warnings: 'قد يسبب تهيج المعدة أو نزيفاً هضمياً؛ يُمنع في الأشهر الأخيرة من الحمل ويجب استشارة الطبيب عند تناول مميعات الدم.'
      }
    },
    'acetaminophen' => {
      'en' => {
        brand_name: 'Tylenol / Doliprane (Acetaminophen)',
        generic_name: 'Acetaminophen (Paracetamol)',
        manufacturer: 'Kenvue / Sanofi Reference',
        purpose: 'Analgesic and antipyretic for headache, fever, muscle aches, and mild-to-moderate pain relief.',
        dosage: 'Adults: 500 mg to 1,000 mg every 4 to 6 hours as needed; maximum 3,000–4,000 mg in 24 hours.',
        warnings: 'Severe liver injury may occur if exceeding the maximum daily dose or combining with alcohol or other acetaminophen medicines.'
      },
      'fr' => {
        brand_name: 'Doliprane / Tylenol (Paracétamol)',
        generic_name: 'Paracétamol (Acétaminophène)',
        manufacturer: 'Sanofi / Référence OpenFDA',
        purpose: 'Antalgique et antipyrétique indiqué contre la fièvre, les maux de tête et les douleurs légères à modérées.',
        dosage: 'Adultes : 500 mg à 1 000 mg toutes les 4 à 6 heures ; maximum 3 000 à 4 000 mg par 24 heures.',
        warnings: 'Un surdosage ou l\'association avec l\'alcool expose à un risque grave d\'atteinte hépatique.'
      },
      'ar' => {
        brand_name: 'دوليبران / تايلينول (باراسيتامول)',
        generic_name: 'باراسيتامول (أسيتامينوفين)',
        manufacturer: 'مرجع OpenFDA الطبي',
        purpose: 'مسكن للألم وخافض للحرارة يُستخدم لعلاج الصداع والحمى وآلام الجسم الخفيفة إلى المتوسطة.',
        dosage: 'للبالغين: 500 إلى 1000 ملغ كل 4 إلى 6 ساعات عند الحاجة؛ الحد الأقصى 3000 إلى 4000 ملغ خلال 24 ساعة.',
        warnings: 'قد يؤدي تجاوز الجرعة اليومية القصوى أو تناوله مع الكحول أو أدوية أخرى تحتوي على الباراسيتامول إلى تلف شديد في الكبد.'
      }
    },
    'amoxicillin' => {
      'en' => {
        brand_name: 'Amoxil (Amoxicillin)',
        generic_name: 'Amoxicillin',
        manufacturer: 'FDA Prescription Reference',
        purpose: 'Penicillin-class antibiotic prescribed for bacterial ear, throat, sinus, urinary, and respiratory infections.',
        dosage: 'Prescription only: typically 500 mg every 8 hours or 875 mg every 12 hours as directed by a physician.',
        warnings: 'Do not use if allergic to penicillins. Complete the full prescribed course to prevent antibiotic resistance.'
      },
      'fr' => {
        brand_name: 'Clamoxyl / Amoxil (Amoxicilline)',
        generic_name: 'Amoxicilline',
        manufacturer: 'Référence Prescription OpenFDA',
        purpose: 'Antibiotique de la famille des pénicillines prescrit pour les infections bactériennes ORL, respiratoires et urinaires.',
        dosage: 'Sur ordonnance uniquement : généralement 500 mg toutes les 8 heures ou 1 g toutes les 12 heures selon prescription.',
        warnings: 'Contre-indiqué en cas d\'allergie aux pénicillines. Terminer l\'intégralité du traitement prescrit.'
      },
      'ar' => {
        brand_name: 'أموكسيل (أموكسيسيلين)',
        generic_name: 'أموكسيسيلين',
        manufacturer: 'مرجع OpenFDA الدوائي',
        purpose: 'مضاد حيوي من عائلة البنسلين يُوصف لعلاج الالتهابات البكتيرية في الأذن والحلق والجيوب الأنفية والجهاز التنفسي.',
        dosage: 'بوصفة طبية فقط: عادةً 500 ملغ كل 8 ساعات أو 875 ملغ كل 12 ساعة وفق إرشادات الطبيب.',
        warnings: 'يُمنع استخدامه لمن لديهم حساسية تجاه البنسلين. يجب إكمال المدة العلاجية كاملة لتجنب مقاومة البكتيريا للمضادات.'
      }
    },
    'loratadine' => {
      'en' => {
        brand_name: 'Claritin (Loratadine)',
        generic_name: 'Loratadine',
        manufacturer: 'Bayer / OTC Reference',
        purpose: 'Non-drowsy second-generation antihistamine for seasonal allergic rhinitis, sneezing, itchy eyes, and hives.',
        dosage: 'Adults & children 6+ years: 10 mg once daily; do not exceed 1 tablet in 24 hours.',
        warnings: 'Consult a clinician before use if you have liver or kidney impairment.'
      },
      'fr' => {
        brand_name: 'Clarityne (Loratadine)',
        generic_name: 'Loratadine',
        manufacturer: 'Bayer / Référence OpenFDA',
        purpose: 'Antihistaminique non sédatif indiqué dans la rhinite allergique saisonnière, les éternuements et l\'urticaire.',
        dosage: 'Adultes et enfants dès 6 ans : 10 mg une fois par jour ; ne pas dépasser 1 comprimé par 24 heures.',
        warnings: 'Demander un avis médical en cas d\'insuffisance hépatique ou rénale.'
      },
      'ar' => {
        brand_name: 'كلاريتين (لوراتادين)',
        generic_name: 'لوراتادين',
        manufacturer: 'مرجع OpenFDA الطبي',
        purpose: 'مضاد هيستامين لا يسبب النعاس يُستخدم لتخفيف حساسية الأنف الموسمية والعطس وحكة العينين والشرى الجلدي.',
        dosage: 'للبالغين والأطفال بعمر 6 سنوات فأكثر: 10 ملغ مرة واحدة يومياً؛ لا تتجاوز قرصاً واحداً خلال 24 ساعة.',
        warnings: 'استشر الطبيب قبل الاستخدام إذا كنت تعاني من أمراض الكبد أو الكلى.'
      }
    },
    'metformin' => {
      'en' => {
        brand_name: 'Glucophage (Metformin)',
        generic_name: 'Metformin Hydrochloride',
        manufacturer: 'FDA Prescription Reference',
        purpose: 'First-line oral antihyperglycemic medication for managing blood glucose levels in Type 2 diabetes.',
        dosage: 'Prescription only: commonly started at 500 mg once or twice daily with meals, titrated by a physician.',
        warnings: 'Monitor kidney function regularly; seek medical care if experiencing unusual fatigue or lactic acidosis symptoms.'
      },
      'fr' => {
        brand_name: 'Glucophage (Metformine)',
        generic_name: 'Chlorhydrate de metformine',
        manufacturer: 'Référence Prescription OpenFDA',
        purpose: 'Antidiabétique oral de première intention pour réguler la glycémie dans le diabète de type 2.',
        dosage: 'Sur ordonnance : généralement 500 mg une à deux fois par jour pendant les repas, ajusté par le médecin.',
        warnings: 'Surveiller la fonction rénale régulièrement et signaler toute fatigue inhabituelle ou douleur musculaire.'
      },
      'ar' => {
        brand_name: 'غلوكوفاج (ميتفورمين)',
        generic_name: 'ميتفورمين هيدروكلوريد',
        manufacturer: 'مرجع OpenFDA الدوائي',
        purpose: 'دواء فموي أساسي لتنظيم مستويات السكر في الدم لدى مرضى السكري من النوع الثاني.',
        dosage: 'بوصفة طبية فقط: يُبدأ عادةً بجرعة 500 ملغ مرة أو مرتين يومياً مع الطعام حسب توجيه الطبيب.',
        warnings: 'يجب متابعة وظائف الكلى بانتظام ومراجعة الطبيب فوراً عند الشعور بإرهاق غير معتاد أو ضيق تنفس.'
      }
    },
    'omeprazole' => {
      'en' => {
        brand_name: 'Prilosec / Mopral (Omeprazole)',
        generic_name: 'Omeprazole',
        manufacturer: 'FDA Reference',
        purpose: 'Proton pump inhibitor (PPI) that reduces stomach acid to treat GERD, frequent heartburn, and gastric ulcers.',
        dosage: 'Adults: 20 mg once daily before a meal for 14 days OTC, or as prescribed by a gastroenterologist.',
        warnings: 'Long-term use should be supervised by a clinician; report difficulty swallowing or persistent abdominal pain.'
      },
      'fr' => {
        brand_name: 'Mopral (Oméprazole)',
        generic_name: 'Oméprazole',
        manufacturer: 'Référence OpenFDA',
        purpose: 'Inhibiteur de la pompe à protons (IPP) réduisant l\'acidité gastrique en cas de reflux (RGO) ou d\'ulcère.',
        dosage: 'Adultes : 20 mg une fois par jour avant un repas, selon la durée recommandée par le médecin.',
        warnings: 'Un traitement prolongé nécessite un suivi médical ; consulter en cas de douleurs persistantes.'
      },
      'ar' => {
        brand_name: 'مورال / بريلوسيك (أوميبرازول)',
        generic_name: 'أوميبرازول',
        manufacturer: 'مرجع OpenFDA الطبي',
        purpose: 'مثبط لمضخة البروتون يقلل إفراز حمض المعدة لعلاج الارتجاع المريئي وحرقة المعدة المتكررة وقرحة المعدة.',
        dosage: 'للبالغين: 20 ملغ مرة واحدة يومياً قبل وجبة الطعام وفق المدة التي يحددها الطبيب.',
        warnings: 'يجب أن يكون الاستخدام طويل الأمد تحت إشراف طبي، مع مراجعة الطبيب عند استمرار الألم أو صعوبة البلع.'
      }
    },
    'aspirin' => {
      'en' => {
        brand_name: 'Bayer Aspirin',
        generic_name: 'Aspirin (Acetylsalicylic Acid)',
        manufacturer: 'Bayer / FDA Reference',
        purpose: 'NSAID and antiplatelet agent used for pain/fever relief and low-dose cardiovascular prevention when prescribed.',
        dosage: 'Pain: 325–650 mg every 4–6 hours. Cardiovascular prevention: 75–100 mg daily strictly under medical advice.',
        warnings: 'Avoid in children/teens with viral illness (Reye syndrome risk); may increase bleeding risk.'
      },
      'fr' => {
        brand_name: 'Aspirine',
        generic_name: 'Acide acétylsalicylique',
        manufacturer: 'Bayer / Référence OpenFDA',
        purpose: 'Antalgique, antipyrétique et antiagrégant plaquettaire utilisé contre la douleur ou en prévention cardiovasculaire.',
        dosage: 'Douleur : 325 à 650 mg toutes les 4 à 6 h. Prévention : 75 à 100 mg/jour uniquement sur prescription.',
        warnings: 'Éviter chez l\'enfant en cas d\'infection virale ; risque accru de saignement gastrique.'
      },
      'ar' => {
        brand_name: 'أسبرين (حمض الأسيتيل ساليسيليك)',
        generic_name: 'أسبرين',
        manufacturer: 'مرجع OpenFDA الطبي',
        purpose: 'مسكن للألم وخافض للحرارة ومضاد لتجمع الصفائح الدموية يُستخدم بجرعات منخفضة للوقاية القلبية بإشراف طبي.',
        dosage: 'للألم: 325 إلى 650 ملغ كل 4–6 ساعات. للوقاية القلبية: 75 إلى 100 ملغ يومياً بوصفة طبية فقط.',
        warnings: 'يُمنع إعطاؤه للأطفال والمراهقين أثناء العدوى الفيروسية؛ وقد يزيد من خطر النزيف المعدي.'
      }
    }
  }.freeze

  CURATED_CONDS = {
    'migraine' => {
      icd10: 'G43.9',
      'en' => { name: 'Migraine', category: 'Neurology',
                summary: 'Recurrent throbbing headache often accompanied by nausea, light sensitivity, or visual aura.' },
      'fr' => { name: 'Migraine', category: 'Neurologie',
                summary: 'Céphalée pulsatile récurrente souvent accompagnée de nausées, photophobie ou aura visuelle.' },
      'ar' => { name: 'الشقيقة (الصداع النصفي)', category: 'طب الأعصاب',
                summary: 'صداع نابض متكرر يصيب غالباً أحد جانبي الرأس وقد يصاحبه غثيان أو حساسية للضوء والصوت.' }
    },
    'asthma' => {
      icd10: 'J45.909',
      'en' => { name: 'Asthma', category: 'Pulmonology / General Medicine',
                summary: 'Chronic airway inflammation causing episodic wheezing, chest tightness, coughing, and shortness of breath.' },
      'fr' => { name: 'Asthme', category: 'Pneumologie / Médecine Générale',
                summary: 'Inflammation chronique des bronches entraînant sifflements, toux, oppression thoracique et essoufflement.' },
      'ar' => { name: 'الربو', category: 'الأمراض الصدرية / الطب العام',
                summary: 'التهاب مزمن في الشعب الهوائية يسبب نوبات من ضيق التنفس وصفير الصدر والسعال المتكرر.' }
    },
    'hypertension' => {
      icd10: 'I10',
      'en' => { name: 'Hypertension (High Blood Pressure)', category: 'Cardiology',
                summary: 'Persistently elevated arterial blood pressure increasing long-term cardiovascular and stroke risk.' },
      'fr' => { name: 'Hypertension Artérielle', category: 'Cardiologie',
                summary: 'Élévation chronique de la pression artérielle augmentant le risque cardiovasculaire à long terme.' },
      'ar' => { name: 'ارتفاع ضغط الدم', category: 'طب القلب',
                summary: 'ارتفاع مستمر في ضغط الدم الشرياني يتطلب متابعة منتظمة للوقاية من مضاعفات القلب والأوعية الدموية.' }
    },
    'diabetes' => {
      icd10: 'E11.9',
      'en' => { name: 'Type 2 Diabetes', category: 'Endocrinology / General Medicine',
                summary: 'Metabolic condition characterized by insulin resistance and elevated blood glucose requiring lifestyle and medical care.' },
      'fr' => { name: 'Diabète de Type 2', category: 'Endocrinologie / Médecine Générale',
                summary: 'Trouble métabolique lié à une résistance à l\'insuline nécessitant suivi glycémique, hygiène de vie et traitement adapté.' },
      'ar' => { name: 'داء السكري (النوع الثاني)', category: 'الغدد الصماء / الطب العام',
                summary: 'حالة استقلابية مزمنة ترتبط بمقاومة الأنسولين وارتفاع سكر الدم وتحتاج إلى نظام غذائي ومتابعة طبية منتظمة.' }
    },
    'allergy' => {
      icd10: 'J30.2',
      'en' => { name: 'Allergic Rhinitis (Allergy)', category: 'General Medicine',
                summary: 'Immune sensitivity to pollen, dust, or dander causing sneezing, nasal congestion, and itchy eyes.' },
      'fr' => { name: 'Rhinite Allergique (Allergie)', category: 'Médecine Générale',
                summary: 'Réaction immunitaire aux pollens ou acariens provoquant éternuements, congestion nasale et démangeaisons.' },
      'ar' => { name: 'الحساسية (التهاب الأنف التحسسي)', category: 'الطب العام',
                summary: 'استجابة مناعية لحبوب اللقاح أو الغبار تسبب العطس واحتقان الأنف وحكة العينين.' }
    },
    'anemia' => {
      icd10: 'D64.9',
      'en' => { name: 'Anemia', category: 'General Medicine',
                summary: 'Reduced hemoglobin or red blood cell count leading to fatigue, pallor, and reduced exercise tolerance.' },
      'fr' => { name: 'Anémie', category: 'Médecine Générale',
                summary: 'Diminution du taux d\'hémoglobine provoquant fatigue, pâleur et essoufflement à l\'effort.' },
      'ar' => { name: 'فقر الدم', category: 'الطب العام',
                summary: 'انخفاض مستوى الهيموغلوبين أو خلايا الدم الحمراء مما يسبب الإرهاق وشحوب البشرة وضيق التنفس عند المجهود.' }
    },
    'eczema' => {
      icd10: 'L20.9',
      'en' => { name: 'Atopic Dermatitis (Eczema)', category: 'Dermatology',
                summary: 'Chronic inflammatory skin condition causing dry, itchy, and irritated patches.' },
      'fr' => { name: 'Dermatite Atopique (Eczéma)', category: 'Dermatologie',
                summary: 'Affection cutanée inflammatoire chronique provoquant sécheresse, rougeurs et démangeaisons.' },
      'ar' => { name: 'الإكزيما (التهاب الجلد التأتبي)', category: 'طب الجلدية',
                summary: 'حالة التهابية مزمنة في الجلد تسبب الجفاف والحكة والاحمرار وتحتاج لترطيب وعناية جلدية متخصصة.' }
    },
    'osteoarthritis' => {
      icd10: 'M19.9',
      'en' => { name: 'Osteoarthritis', category: 'Orthopedics',
                summary: 'Degenerative joint condition involving cartilage wear, stiffness, and activity-related pain.' },
      'fr' => { name: 'Arthrose', category: 'Orthopédie',
                summary: 'Usure progressive du cartilage articulaire causant raideur et douleurs mécaniques.' },
      'ar' => { name: 'خشونة المفاصل', category: 'جراحة العظام',
                summary: 'تآكل تدريجي في غضاريف المفاصل يؤدي إلى تيبس وألم يزداد مع الحركة والمجهود.' }
    }
  }.freeze

  def self.normalize_locale(locale)
    val = locale.to_s.downcase.strip
    %w[en fr ar].include?(val) ? val : 'en'
  end

  def self.translate_query_to_english(raw_query)
    clean = raw_query.to_s.strip
    return '' if clean.blank?

    exact = QUERY_MAP[clean] || QUERY_MAP[clean.downcase]
    return exact if exact

    QUERY_MAP.each do |term, en_term|
      return en_term if clean.downcase.include?(term.downcase)
    end

    return clean if clean.ascii_only?

    gemini_translate_query(clean) || clean
  end

  def self.curated_medication(english_query, locale)
    key = match_curated_key(english_query, CURATED_MEDS)
    return nil unless key

    entry = CURATED_MEDS[key][locale] || CURATED_MEDS[key]['en']
    [entry]
  end

  def self.curated_condition(english_query, locale)
    key = match_curated_key(english_query, CURATED_CONDS)
    return nil unless key

    data = CURATED_CONDS[key]
    entry = data[locale] || data['en']
    [entry.merge(icd10: data[:icd10])]
  end

  def self.default_medications(locale)
    %w[ibuprofen acetaminophen amoxicillin loratadine].map { |k| CURATED_MEDS[k][locale] || CURATED_MEDS[k]['en'] }
  end

  def self.default_conditions(locale)
    %w[migraine asthma hypertension diabetes].map do |k|
      data = CURATED_CONDS[k]
      (data[locale] || data['en']).merge(icd10: data[:icd10])
    end
  end

  def self.translate_results(type:, normalized_query:, items:, locale:)
    return items if locale == 'en' || items.blank?

    cache_key = ['health_ref_tx', type, normalized_query.downcase, locale].join(':')
    Rails.cache.fetch(cache_key, expires_in: 24.hours) do
      if ENV['GEMINI_API_KEY'].present?
        translated = gemini_translate_batch(type, items, locale)
        return translated if translated.present?
      end

      curated = type == 'medications' ? curated_medication(normalized_query, locale) : curated_condition(normalized_query, locale)
      return curated if curated.present?

      localize_generic_items(type, items, locale)
    end
  end

  def self.match_curated_key(query, hash)
    q = query.to_s.downcase.strip
    return nil if q.blank?

    hash.keys.find { |k| q.include?(k) || k.include?(q) }
  end

  def self.localize_generic_items(type, items, locale)
    items.map do |item|
      if type == 'medications'
        localize_generic_medication(item, locale)
      else
        localize_generic_condition(item, locale)
      end
    end
  end

  def self.localize_generic_medication(item, locale)
    name = item[:generic_name].presence || item[:brand_name]
    if locale == 'ar'
      {
        brand_name: item[:brand_name],
        generic_name: name,
        manufacturer: 'مرجع OpenFDA الدوائي',
        purpose: "دواء مسجل في قاعدة بيانات OpenFDA (#{name}). يرجى مراجعة الطبيب أو الصيدلي لتحديد دواعي الاستعمال المناسبة لحالتك.",
        dosage: 'تُحدد الجرعة الدقيقة وفق وصفة الطبيب أو إرشادات النشرة الدوائية المعتمدة.',
        warnings: 'استشر طبيباً أو صيدلياً قبل الاستخدام للتأكد من عدم وجود تداخلات دوائية أو موانع استعمال.'
      }
    else
      {
        brand_name: item[:brand_name],
        generic_name: name,
        manufacturer: 'Référence OpenFDA',
        purpose: "Médicament référencé dans la base OpenFDA (#{name}). Consultez un médecin ou pharmacien pour les indications adaptées.",
        dosage: 'La posologie exacte doit suivre l\'ordonnance médicale ou la notice officielle.',
        warnings: 'Demandez conseil à un professionnel de santé pour vérifier les contre-indications et interactions.'
      }
    end
  end

  def self.localize_generic_condition(item, locale)
    icd = item[:icd10].presence || 'N/A'
    if locale == 'ar'
      {
        name: item[:name],
        icd10: icd,
        category: 'مرجع NIH الطبي',
        summary: "حالة طبية موثقة في قاعدة بيانات NIH ClinicalTables (رمز التصنيف الدولي: #{icd}). يُنصح باستشارة طبيب مختص للتقييم السريري."
      }
    else
      {
        name: item[:name],
        icd10: icd,
        category: 'Référence Clinique NIH',
        summary: "Pathologie indexée par NIH ClinicalTables (code CIM-10 : #{icd}). Consultez un spécialiste pour une évaluation clinique."
      }
    end
  end

  def self.gemini_translate_query(query)
    return nil if ENV['GEMINI_API_KEY'].blank?

    Rails.cache.fetch("health_ref_q_en:#{query}", expires_in: 24.hours) do
      prompt = "Translate this medical drug or condition term to a concise English search keyword only (1-3 words, no punctuation): #{query}"
      text = call_gemini_text(prompt, json_mode: false)
      text.to_s.strip.gsub(/[^a-zA-Z0-9\s-]/, '').presence
    end
  rescue StandardError
    nil
  end

  def self.gemini_translate_batch(type, items, locale)
    target_lang = locale == 'ar' ? 'Arabic' : 'French'
    prompt = <<~PROMPT
      Translate all text values in the following JSON array of #{type} into natural, medically accurate #{target_lang}.
      Keep the exact same JSON array structure and exact keys. Keep standard acronyms (OpenFDA, NIH, ICD-10 codes) intact.
      Return ONLY valid JSON array:
      #{items.to_json}
    PROMPT

    raw = call_gemini_text(prompt, json_mode: true)
    return nil if raw.blank?

    parsed = JSON.parse(raw)
    parsed.is_a?(Array) && parsed.any? ? parsed : nil
  rescue StandardError
    nil
  end

  def self.call_gemini_text(prompt, json_mode: true)
    model = ENV.fetch('GEMINI_MODEL', 'gemini-2.5-flash')
    uri = URI("https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 3
    http.read_timeout = 8

    req = Net::HTTP::Post.new(uri)
    req['Content-Type'] = 'application/json'
    req['x-goog-api-key'] = ENV.fetch('GEMINI_API_KEY', nil)
    gen_config = { temperature: 0.1 }
    gen_config[:responseMimeType] = 'application/json' if json_mode
    req.body = { contents: [{ parts: [{ text: prompt }] }], generationConfig: gen_config }.to_json

    res = http.request(req)
    return nil unless res.is_a?(Net::HTTPSuccess)

    JSON.parse(res.body).dig('candidates', 0, 'content', 'parts', 0, 'text')
  end
end
