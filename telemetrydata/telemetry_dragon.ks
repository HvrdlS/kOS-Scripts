wait 2.
print "Logging Telemetry for Dragon - Powered by kOS & HardiX".

CD("0:/telemetrydata/telemetry/").

if exists("0:/telemetrydata/telemetry/dragon_speed.txt") { // Basically reset log files so they don't get massive over time
    deletePath("0:/telemetrydata/telemetry/dragon_speed.txt").
    log "NO DATA" to dragon_speed.txt.
}
if exists("0:/telemetrydata/telemetry/dragon_altitude.txt") {
    deletePath("0:/telemetrydata/telemetry/dragon_altitude.txt").
    log "NO DATA" to dragon_altitude.txt.
}
if exists("0:/telemetrydata/telemetry/dragon_apoapsis.txt") {
    deletePath("0:/telemetrydata/telemetry/dragon_apoapsis.txt").
    log "NO DATA" to dragon_apoapsis.txt.
}
if exists("0:/telemetrydata/telemetry/dragon_etatoapoapsis.txt") {
    deletePath("0:/kaiospace/telemetry/dragon_etatoapoapsis.txt").
    log "NO DATA" to dragon_etatoapoapsis.txt.
}
if exists("0:/telemetrydata/telemetry/dragon_periapsis.txt") {
    deletePath("0:/telemetrydata/telemetry/dragon_periapsis.txt").
    log "NO DATA" to dragon_periapsis.txt.
}
if exists("0:/telemetrydata/telemetry/dragon_inclination.txt") {
    deletePath("0:/telemetrydata/telemetry/dragon_inclination.txt").
    log "NO DATA" to dragon_inclination.txt.
}

until false { // Infinite loop
    log floor(ship:airspeed * 3.6) to dragon_speed.txt. // Log in rounded KM/h
    log floor(ship:altitude / 1000, 1) to dragon_altitude.txt. // Log in rounded KM
    log floor(ship:apoapsis / 1000, 1) to dragon_apoapsis.txt. 
    log floor(eta:apoapsis / 60, 2) to dragon_etatoapoapsis.txt. 
    log floor(ship:periapsis / 1000, 1) to dragon_periapsis.txt. 
    log floor(ship:orbit:inclination, 1) to dragon_inclination.txt. 
    wait 0.1. // Slow down the script if it's lagging you
}