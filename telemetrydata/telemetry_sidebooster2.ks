wait 2.
print "Logging Telemetry for Side Booster 2 - Powered by kOS & KaioSpace".

CD("0:/kaiospace/telemetry/").

if exists("0:/kaiospace/telemetry/sidebooster2_speed.txt") { // Basically reset log files so they don't get massive over time
    deletePath("0:/kaiospace/telemetry/sidebooster2_speed.txt").
    log "NO DATA" to sidebooster2_speed.txt.
}
if exists("0:/kaiospace/telemetry/sidebooster2_altitude.txt") {
    deletePath("0:/kaiospace/telemetry/sidebooster2_altitude.txt").
    log "NO DATA" to sidebooster2_altitude.txt.
}

until false { // Infinite loop
    log floor(ship:airspeed * 3.6) to sidebooster2_speed.txt. // Log in rounded KM/h
    log floor(ship:altitude / 1000, 1) to sidebooster2_altitude.txt. // Log in rounded KM
    wait 0.1. // Slow down the script if it's lagging you
}
