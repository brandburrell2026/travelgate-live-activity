require 'json'

package = JSON.parse(File.read(File.join(__dir__, '..', 'package.json')))

Pod::Spec.new do |s|
  s.name           = 'TravelGateLiveActivityModule'
  s.version        = package['version']
  s.summary        = 'TravelGate ActivityKit + WidgetKit bridge'
  s.description    = 'JS bridge that starts, updates, and ends ActivityKit Live Activities and writes snapshots to a shared App Group for WidgetKit widgets.'
  s.author         = ''
  s.homepage       = 'https://travelgate.app'
  s.platforms      = { :ios => '16.2' }
  s.source         = { :git => '' }
  s.static_framework = true

  s.dependency 'ExpoModulesCore'

  s.swift_version = '5.9'
  s.source_files = "**/*.{h,m,swift}"
end
