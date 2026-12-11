require 'net/http'
require 'json'
require 'uri'

class HealthReferenceService
  OPENFDA_URL = 'https://api.fda.gov/drug/label.json'.freeze
  NIH_CONDITIONS_URL = 'https://clinicaltables.nlm.nih.gov/api/conditions/v3/search'.freeze

  FALLBACK_MEDICATIONS = [
    {
      brand_name: 'Advil / Motrin',
      generic_name: 'Ibuprofen',
      manufacturer: 'Haleon / OTC Reference',
      purpose: 'Nonsteroidal anti-inflammatory drug (NSAID) used to reduce fever and relieve mild to moderate pain.',
      dosage: 'Adults: 200 mg to 400 mg every 4 to 6 hours as needed; do not exceed 1200 mg/day OTC unless directed.',
      warnings: 'May cause stomach bleeding or kidney strain; avoid in late pregnancy and consult a clinician if on blood thinners.'
    },
    {
      brand_name: 'Tylenol / Doliprane',
      generic_name: 'Acetaminophen (Paracetamol)',
      manufacturer: 'Kenvue / Sanofi Reference',
      purpose: 'Analgesic and antipyretic for headache, fever, muscle aches, and mild pain relief.',
      dosage: 'Adults: 500 mg to 1000 mg every 4 to 6 hours as needed; maximum 3000-4000 mg in 24 hours.',
      warnings: 'Severe liver damage may occur if exceeding maximum daily dose or combining with alcohol or other acetaminophen products.'
    },
    {
      brand_name: 'Amoxil',
      generic_name: 'Amoxicillin',
      manufacturer: 'Generic Rx Reference',
      purpose: 'Penicillin-class antibiotic prescribed for bacterial ear, throat, sinus, and respiratory infections.',
      dosage: 'Prescription only: typically 500 mg every 8 hours or 875 mg every 12 hours per physician orders.',
      warnings: 'Do not take if allergic to penicillins. Complete the full prescribed course to prevent antibiotic resistance.'
    },
    {
      brand_name: 'Claritin',
      generic_name: 'Loratadine',
      manufacturer: 'Bayer / OTC Reference',
      purpose: 'Non-drowsy antihistamine for seasonal allergic rhinitis, sneezing, itchy eyes, and hives.',
      dosage: 'Adults & children 6+ years: 10 mg once daily; do not exceed 1 tablet in 24 hours.',
      warnings: 'Consult a doctor before use if you have liver or kidney disease.'
    },
    {
      brand_name: 'Lipitor',
      generic_name: 'Atorvastatin Calcium',
      manufacturer: 'Pfizer / Generic Rx Reference',
      purpose: 'Statin medication used to lower LDL cholesterol and reduce cardiovascular event risk.',
      dosage: 'Prescription only: 10 mg to 80 mg once daily as prescribed by a cardiologist or physician.',
      warnings: 'Report unexplained muscle pain or weakness promptly; periodic liver enzyme monitoring may be advised.'
    }
  ].freeze

  FALLBACK_CONDITIONS = [
    { name: 'Migraine', icd10: 'G43.9', category: 'Neurology',
      summary: 'Recurrent throbbing headache often accompanied by nausea, light sensitivity, or visual aura.' },
    { name: 'Hypertension (High Blood Pressure)', icd10: 'I10', category: 'Cardiology',
      summary: 'Persistently elevated arterial blood pressure increasing long-term cardiovascular risk.' },
    { name: 'Atopic Dermatitis (Eczema)', icd10: 'L20.9', category: 'Dermatology',
      summary: 'Chronic inflammatory skin condition causing dry, itchy, and irritated skin patches.' },
    { name: 'Osteoarthritis', icd10: 'M19.9', category: 'Orthopedics',
      summary: 'Degenerative joint condition involving cartilage wear, stiffness, and activity-related pain.' },
    { name: 'Allergic Conjunctivitis', icd10: 'H10.1', category: 'Ophthalmology',
      summary: 'Eye inflammation triggered by airborne allergens causing redness, tearing, and itching.' },
    { name: 'Dental Caries', icd10: 'K02.9', category: 'Dental Care',
      summary: 'Localized demineralization and decay of tooth enamel requiring restorative dental care.' },
    { name: 'Seasonal Allergic Rhinitis', icd10: 'J30.2', category: 'General Medicine',
      summary: 'Immune response to pollen causing nasal congestion, sneezing, and throat irritation.' }
  ].freeze

  def self.search_medications(query)
    clean_q = query.to_s.strip
    return { query: clean_q, source: 'OpenFDA (Cached Reference)', results: FALLBACK_MEDICATIONS.first(4) } if clean_q.blank?

    cache_key = "health_ref:meds:#{clean_q.downcase}"
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      fetch_openfda(clean_q)
    end
  end

  def self.search_conditions(query)
    clean_q = query.to_s.strip
    return { query: clean_q, source: 'NIH ClinicalTables (Cached Reference)', results: FALLBACK_CONDITIONS.first(5) } if clean_q.blank?

    cache_key = "health_ref:conds:#{clean_q.downcase}"
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      fetch_nih_conditions(clean_q)
    end
  end

  def self.fetch_openfda(query)
    encoded = URI.encode_www_form_component(query)
    uri = URI("#{OPENFDA_URL}?search=openfda.brand_name:#{encoded}+openfda.generic_name:#{encoded}&limit=5")
    body = http_get_json(uri)
    items = (body['results'] || []).map { |item| normalize_openfda_item(item) }.compact
    return { query:, source: 'OpenFDA', results: items } if items.any?

    fallback_medications(query)
  rescue StandardError
    fallback_medications(query)
  end

  def self.fetch_nih_conditions(query)
    encoded = URI.encode_www_form_component(query)
    uri = URI("#{NIH_CONDITIONS_URL}?terms=#{encoded}&ef=icd10cm_codes,primary_name,consumer_name,info_link_data&maxList=8")
    body = http_get_json(uri)
    items = normalize_nih_items(body)
    return { query:, source: 'NIH ClinicalTables', results: items } if items.any?

    fallback_conditions(query)
  rescue StandardError
    fallback_conditions(query)
  end

  def self.http_get_json(uri)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = 3
    http.read_timeout = 5
    response = http.request(Net::HTTP::Get.new(uri))
    raise "HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    JSON.parse(response.body)
  end

  def self.normalize_openfda_item(item)
    openfda = item['openfda'] || {}
    brand = Array(openfda['brand_name']).first
    generic = Array(openfda['generic_name']).first
    return nil if brand.blank? && generic.blank?

    {
      brand_name: brand || generic,
      generic_name: generic || brand,
      manufacturer: Array(openfda['manufacturer_name']).first || 'FDA Registered Label',
      purpose: truncate_text(Array(item['purpose'] || item['indications_and_usage']).first),
      dosage: truncate_text(Array(item['dosage_and_administration']).first),
      warnings: truncate_text(Array(item['warnings'] || item['boxed_warning']).first)
    }
  end

  def self.normalize_nih_items(body)
    return [] unless body.is_a?(Array) && body.length >= 4

    extra = body[2] || {}
    display_rows = body[3] || []
    icd_list = extra['icd10cm_codes'] || []

    display_rows.each_with_index.map do |row, idx|
      name = Array(row).first.to_s
      icd = Array(icd_list[idx]).first.to_s
      {
        name:,
        icd10: icd.presence || 'N/A',
        category: 'NIH Clinical Reference',
        summary: "Verified medical condition indexed by NIH/NLM ClinicalTables (#{icd.presence || 'Clinical Code'})."
      }
    end
  end

  def self.fallback_medications(query)
    q = query.downcase
    matches = FALLBACK_MEDICATIONS.select do |med|
      med[:brand_name].downcase.include?(q) || med[:generic_name].downcase.include?(q) || med[:purpose].downcase.include?(q)
    end
    {
      query:,
      source: 'OpenFDA (Fallback Reference)',
      results: matches.any? ? matches : FALLBACK_MEDICATIONS.first(3)
    }
  end

  def self.fallback_conditions(query)
    q = query.downcase
    matches = FALLBACK_CONDITIONS.select do |cond|
      cond[:name].downcase.include?(q) || cond[:summary].downcase.include?(q) || cond[:category].downcase.include?(q)
    end
    {
      query:,
      source: 'NIH ClinicalTables (Fallback Reference)',
      results: matches.any? ? matches : FALLBACK_CONDITIONS.first(4)
    }
  end

  def self.truncate_text(text)
    str = text.to_s.squish
    return 'Consult label or licensed pharmacist for full clinical guidance.' if str.blank?

    str.length > 260 ? "#{str[0..257]}..." : str
  end
end
