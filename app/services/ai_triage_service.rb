require 'net/http'
require 'json'
require 'uri'

class AiTriageService
  SPECIALTY_KEYWORDS = {
    'Cardiology' => %w[chest heart palpitation blood pressure hypertension breath cardiac coeur poitrine قلب ضغط],
    'Dermatology' => %w[skin rash acne eczema itch mole allergy peau éruption eczéma جلد طفح حساسية],
    'Pediatrics' => %w[child baby infant toddler kid fever pediatric enfant bébé fièvre طفل رضيع],
    'Neurology' => %w[migraine headache dizzy numbness nerve seizure memory tête vertige صداع نصفي أعصاب],
    'Orthopedics' => %w[knee joint back bone fracture sprain shoulder muscle genou dos épaule ركبة ظهر عظام مفاصل],
    'Ophthalmology' => %w[eye vision blurry red eye lens sight oeil vue yeux عين نظر بصر],
    'Dental Care' => %w[tooth teeth gum cavity jaw molar dent gencive أسنان ضرس لثة],
    'Endocrinology' => %w[diabetes thyroid insulin hormone glucose metabolism diabète thyroïde سكري غدة درقية هرمون],
    'Pulmonology' => %w[asthma cough wheezing lung bronchitis breathing asthme toux poumon ربو سعال رئة تنفس],
    'ENT / Otolaryngology' => %w[ear nose throat sinus tonsil hearing vertigo oreille nez gorge sinusite أذن أنف حنجرة جيوب],
    'Psychiatry' => %w[anxiety depression stress panic insomnia mental anxiété dépression sommeil قلق اكتئاب توتر أرق نفسي],
    'Gynecology & Obstetrics' => %w[pregnancy prenatal gynecology menstrual pelvic grossesse gynécologie حمل نساء توليد],
    'Rheumatology' => %w[arthritis lupus gout inflammation swollen joints arthrite rhumatisme روماتيزم التهاب مفاصل]
  }.freeze

  URGENT_KEYWORDS = %w[
    severe chest pain shortness of breath fainting unconscious stroke bleeding
    douleur thoracique essoufflement évanouissement saignement
    ألم شديد في الصدر ضيق التنفس إغماء نزيف
  ].freeze

  DISCLAIMERS = {
    'en' => 'This AI Care Navigator provides general guidance only and is not a medical diagnosis. In an emergency, call local emergency services immediately.',
    'fr' => 'Cet assistant fournit uniquement une orientation générale et ne remplace pas un diagnostic médical. En cas d\'urgence, appelez les secours.',
    'ar' => 'يوفر مساعد التوجيه الطبي إرشادات عامة فقط ولا يُعد تشخيصاً طبياً. في حالات الطوارئ، يرجى الاتصال بخدمات الطوارئ فوراً.'
  }.freeze

  CARE_TIPS = {
    'en' => [
      'Note when your symptoms began, their intensity, and any triggers.',
      'Bring a list of current medications, allergies, and recent lab results.',
      'Stay hydrated and avoid strenuous exertion until evaluated by a clinician.'
    ],
    'fr' => [
      'Notez le début de vos symptômes, leur intensité et les facteurs déclenchants.',
      'Apportez la liste de vos médicaments actuels, allergies et bilans récents.',
      'Hydratez-vous bien et évitez les efforts intenses avant votre consultation.'
    ],
    'ar' => [
      'دوّن متى بدأت الأعراض وشدتها وأي محفزات لاحظتها.',
      'أحضر قائمة بالأدوية الحالية والحساسية ونتائج الفحوصات الأخيرة.',
      'حافظ على شرب الماء وتجنب المجهود الشاق حتى تقييم الطبيب.'
    ]
  }.freeze

  def self.evaluate(symptoms:, locale: 'en')
    lang = %w[en fr ar].include?(locale.to_s.downcase) ? locale.to_s.downcase : 'en'
    clean_symptoms = symptoms.to_s.strip

    gemini_result = call_gemini(clean_symptoms, lang) if ENV['GEMINI_API_KEY'].present? && clean_symptoms.present?
    return gemini_result if gemini_result

    deterministic_fallback(clean_symptoms, lang)
  end

  def self.call_gemini(symptoms, lang)
    model = ENV.fetch('GEMINI_MODEL', 'gemini-2.5-flash')
    uri = URI("https://generativelanguage.googleapis.com/v1beta/models/#{model}:generateContent")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 4
    http.read_timeout = 8

    request = Net::HTTP::Post.new(uri)
    request['Content-Type'] = 'application/json'
    request['x-goog-api-key'] = ENV.fetch('GEMINI_API_KEY', nil)
    request.body = gemini_payload(symptoms, lang).to_json

    response = http.request(request)
    return nil unless response.is_a?(Net::HTTPSuccess)

    parse_gemini_response(JSON.parse(response.body), lang)
  rescue StandardError
    nil
  end

  def self.gemini_payload(symptoms, lang)
    specialties = Doctor.active.distinct.pluck(:specialization).join(', ')
    prompt = <<~PROMPT
      You are a clinical triage router for Health Clinic.
      Patient symptoms: "#{symptoms}"
      Respond in language code "#{lang}" with ONLY valid JSON matching:
      {"recommendedSpecialty": "<one of: #{specialties.presence || 'General Medicine'}>", "urgencyLevel": "<routine|soon|urgent>", "careTips": ["tip1", "tip2", "tip3"]}
    PROMPT

    {
      contents: [{ parts: [{ text: prompt }] }],
      generationConfig: { responseMimeType: 'application/json', temperature: 0.2 }
    }
  end

  def self.parse_gemini_response(body, lang)
    text = body.dig('candidates', 0, 'content', 'parts', 0, 'text')
    return nil if text.blank?

    parsed = JSON.parse(text)
    specialty = parsed['recommendedSpecialty'].presence || 'General Medicine'
    urgency = %w[routine soon urgent].include?(parsed['urgencyLevel']) ? parsed['urgencyLevel'] : 'routine'
    tips = Array(parsed['careTips']).first(4).presence || CARE_TIPS[lang]

    build_response(specialty, urgency, tips, lang, "gemini (#{ENV.fetch('GEMINI_MODEL', 'gemini-2.5-flash')})")
  end

  def self.deterministic_fallback(symptoms, lang)
    down = symptoms.downcase
    specialty = detect_specialty(down)
    urgency = detect_urgency(down)
    build_response(specialty, urgency, CARE_TIPS[lang], lang, 'clinical_fallback')
  end

  def self.detect_specialty(down)
    SPECIALTY_KEYWORDS.each do |spec, words|
      return spec if words.any? { |w| down.include?(w) }
    end
    'General Medicine'
  end

  def self.detect_urgency(down)
    return 'urgent' if URGENT_KEYWORDS.any? { |w| down.include?(w) }
    return 'soon' if down.length > 60 || down.include?('fever') || down.include?('pain') || down.include?('ألم')

    'routine'
  end

  def self.build_response(specialty, urgency, tips, lang, source)
    matched_docs = Doctor.active
      .where('LOWER(specialization) = ?', specialty.downcase)
      .order(rating: :desc)
      .limit(3)

    matched_docs = Doctor.active.order(rating: :desc).limit(3) if matched_docs.empty?
    first_tr = matched_docs.first&.translations || {}
    localized_specialty = first_tr.dig(lang, 'specialization').presence || specialty

    {
      recommendedSpecialty: localized_specialty,
      recommendedSpecialtyKey: specialty,
      urgencyLevel: urgency,
      careTips: tips,
      matchedDoctorIds: matched_docs.pluck(:id),
      disclaimer: DISCLAIMERS[lang],
      source:
    }
  end
end
