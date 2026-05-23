globalNetConnect VDD -type pgpin -pin VDD -inst * -verbose
globalNetConnect VSS -type pgpin -pin VSS -inst * -verbose
globalNetConnect VDD -type tiehi              -verbose
globalNetConnect VSS -type tielo              -verbose

addRing \
    -nets           { VDD VSS }                         \
    -type           core_rings                          \
    -layer          {top M5 bottom M5 left M6 right M6} \
    -width          2.4                                 \
    -spacing        0.8                                 \
    -offset         1.0                                 \
    -center         0                                   \
    -extend_corner  { tl tr bl br }                     \
    -jog_distance   0.0                                 \
    -threshold      0.0

addStripe \
    -nets                  { VDD VSS }    \
    -layer                 M5             \
    -direction             vertical       \
    -width                 1.2            \
    -spacing               0.6            \
    -set_to_set_distance   20             \
    -start_from            left           \
    -switch_layer_over_obs 0              \
    -extend_to             design_boundary

sroute \
    -connect          { corePin }   \
    -nets             { VDD VSS }   \
    -layerChangeRange { M1 M3 }     \
    -allowJogging     1             \
    -allowLayerChange 1             \
    -crossoverViaLayerRange { M1 M3 }

verifyGeometry
verifyConnectivity -type special

saveDesign db_3_power.enc
puts "Stage 3 power complete."
