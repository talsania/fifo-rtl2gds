floorPlan -site CoreSite \
          -r 1.0 0.65 \
          10 10 10 10

fit

checkFPlan

saveDesign db_2_floorplan.enc
puts "2 floorplan complete."
