Rswag::Ui.configure do |c|
  c.openapi_endpoint '/api-docs/v1/swagger.yaml', 'Health Clinic API v1'
  c.config_object[:validatorUrl] = nil
end
