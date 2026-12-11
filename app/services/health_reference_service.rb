require 'net/http'
require 'json'
require 'uri'

class HealthReferenceService
  OPENFDA_URL = 'https://api.fda.gov/drug/label.json'.freeze
  NIH_CONDITIONS_URL = 'https://clinicaltables.nlm.nih.gov/api/conditions/v3/search'.freeze

  def self.search_medications(query, locale: 'en')
    lang = HealthReferenceTranslator.normalize_locale(locale)
    clean_q = query.to_s.strip

    if clean_q.blank?
      return {
        query: clean_q,
        locale: lang,
        source: 'OpenFDA',
        results: HealthReferenceTranslator.default_medications(lang)
      }
    end

    en_query = HealthReferenceTranslator.translate_query_to_english(clean_q)
    cache_key = "health_ref:meds:#{en_query.downcase}:#{lang}"
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      fetch_and_localize_medications(clean_q, en_query, lang)
    end
  end

  def self.search_conditions(query, locale: 'en')
    lang = HealthReferenceTranslator.normalize_locale(locale)
    clean_q = query.to_s.strip

    if clean_q.blank?
      return {
        query: clean_q,
        locale: lang,
        source: 'NIH ClinicalTables',
        results: HealthReferenceTranslator.default_conditions(lang)
      }
    end

    en_query = HealthReferenceTranslator.translate_query_to_english(clean_q)
    cache_key = "health_ref:conds:#{en_query.downcase}:#{lang}"
    Rails.cache.fetch(cache_key, expires_in: 12.hours) do
      fetch_and_localize_conditions(clean_q, en_query, lang)
    end
  end

  def self.fetch_and_localize_medications(original_query, en_query, lang)
    raw = fetch_openfda(en_query)
    if raw.any?
      localized = HealthReferenceTranslator.translate_results(
        type: 'medications', normalized_query: en_query, items: raw, locale: lang
      )
      return { query: original_query, locale: lang, source: 'OpenFDA', results: localized }
    end

    fallback = HealthReferenceTranslator.curated_medication(en_query, lang) ||
               HealthReferenceTranslator.default_medications(lang).first(3)
    { query: original_query, locale: lang, source: 'OpenFDA', results: fallback }
  end

  def self.fetch_and_localize_conditions(original_query, en_query, lang)
    raw = fetch_nih_conditions(en_query)
    if raw.any?
      localized = HealthReferenceTranslator.translate_results(
        type: 'conditions', normalized_query: en_query, items: raw, locale: lang
      )
      return { query: original_query, locale: lang, source: 'NIH ClinicalTables', results: localized }
    end

    fallback = HealthReferenceTranslator.curated_condition(en_query, lang) ||
               HealthReferenceTranslator.default_conditions(lang).first(4)
    { query: original_query, locale: lang, source: 'NIH ClinicalTables', results: fallback }
  end

  def self.fetch_openfda(query)
    encoded = URI.encode_www_form_component(query)
    uri = URI("#{OPENFDA_URL}?search=openfda.brand_name:#{encoded}+openfda.generic_name:#{encoded}&limit=4")
    body = http_get_json(uri)
    (body['results'] || []).map { |item| normalize_openfda_item(item) }.compact
  rescue StandardError
    []
  end

  def self.fetch_nih_conditions(query)
    encoded = URI.encode_www_form_component(query)
    uri = URI("#{NIH_CONDITIONS_URL}?terms=#{encoded}&ef=icd10cm_codes,primary_name,consumer_name&maxList=6")
    body = http_get_json(uri)
    normalize_nih_items(body)
  rescue StandardError
    []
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

  def self.truncate_text(text)
    str = text.to_s.squish
    return 'Consult label or licensed pharmacist for full clinical guidance.' if str.blank?

    str.length > 260 ? "#{str[0..257]}..." : str
  end
end
