require_relative "lib/decidim_zoom/version"

Gem::Specification.new do |spec|
  spec.name        = "decidim_zoom"
  spec.version     = DecidimZoom::VERSION
  spec.authors     = ["Harmony UK"]
  spec.email       = ["gensec@harmonyuk.org"]
  spec.homepage    = "https://www.harmonyuk.org"
  spec.summary     = "Decidim Zoom is an integration for Decidim which allows iframe integration of Zoom meetings."
  spec.description = "Add more here later."

  # Prevent pushing this gem to RubyGems.org. To allow pushes either set the "allowed_push_host"
  # to allow pushing to a single host or delete this section to allow pushing to any host.
  # spec.metadata["allowed_push_host"] = "TODO: Set to 'http://mygemserver.com'"

  spec.metadata["homepage_uri"] = spec.homepage
#  spec.metadata["source_code_uri"] = "TODO: Put your gem's public repo URL here."
#  spec.metadata["changelog_uri"] = "TODO: Put your gem's CHANGELOG.md URL here."

  spec.files = Dir["{app,config,db,lib,public}/**/*", "MIT-LICENSE", "Rakefile", "README.md", "Package.json", "yarn.lock"]

  spec.add_dependency "rails", ">= 7.0.8.7"
  spec.add_dependency "httparty"
  spec.add_dependency "jwt"
  spec.add_dependency "rectify"
end
