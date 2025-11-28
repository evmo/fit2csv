#!/bin/bash

echo "Installing fit2csv gem..."

bundle install
gem build fit2csv.gemspec
gem install fit2csv-0.1.0.gem

echo "Installation complete!"
echo ""
echo "Usage: fit2csv activity.fit -o output.csv"
