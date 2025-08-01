platform :ios, '13.0'

target 'HomeService' do
  use_frameworks!

  # Thay 'Release_swift' bằng branch thực tế, ví dụ 'main'
  pod "MomoiOSSwiftSdk", :git => "https://github.com/momodevelopment/MomoiOSSwiftSdk.git", :branch => "master", submodules: true
  pod 'GoogleSignIn', '~> 7.0'

  post_install do |installer|
    installer.pods_project.targets.each do |target|
      target.build_configurations.each do |config|
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
      end
    end
  end
end