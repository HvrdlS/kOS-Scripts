wait 2.
print "Logging Telemetry for Center Booster - Powered by kOS & HardiX".

CD("0:/telemetrydata/telemetry/").

if exists("0:/telemetrydata/telemetry/centerbooster_speed.txt") { // Basically reset log files so they dont get massive over time
    deletePath("0:/telemetrydata/telemetry/centerbooster_speed.txt").
    log "NO DATA" to centerbooster_speed.txt.
}
if exists("0:/telemetrydata/telemetry/centerbooster_altitude.txt") {
    deletePath("0:/telemetrydata/telemetry/centerbooster_altitude.txt").
    log "NO DATA" to centerbooster_altitude.txt.
}

until false { // Infinite loop
    log floor(ship:airspeed * 3.6) to centerbooster_speed.txt. // Log in rounded KM/h
    log floor(ship:altitude / 1000, 1) to centerbooster_altitude.txt. // Log in rounded KM
    wait 0.1. // Slow down the script if it's lagging you
}
