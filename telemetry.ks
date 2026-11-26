until false { // Infinite loop
    print "Speed:" + round(ship:airspeed * 3.6)   at(1, 1).. // Log in rounded KM/h
    print "Altitude:" + round(ship:altitude / 1000, 1)   at(1, 2).. // Log in rounded KM
    print "Apoapsis:" + round(ship:apoapsis / 1000, 1)   at(1, 3).. 
    print "TimeToApoapsis:" + round(eta:apoapsis / 60, 2)   at(1, 4).. 
    print "Periapsis:" + round(ship:periapsis / 1000, 1)   at(1, 5).. 
    print "T+:" + round(time:seconds, 2)   at(1, 6). 
    wait 0.1. // Slow down the script if it's lagging you
}