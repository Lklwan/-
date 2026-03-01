.PHONY: project open clean

# Generate the Xcode project from project.yml
project:
	@which xcodegen > /dev/null || (echo "Installing XcodeGen..." && brew install xcodegen)
	xcodegen generate

# Generate and open the project in Xcode
open: project
	open TechFacts.xcodeproj

# Remove generated project
clean:
	rm -rf TechFacts.xcodeproj
