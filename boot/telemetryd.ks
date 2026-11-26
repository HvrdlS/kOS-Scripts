clearscreen.
until false { 
    clearscreen.
    print "Speed(km/h):" + round(ship:velocity:surface:mag*4, 2)   at(1, 2). 
    print "Altitude(km):" + round(ship:altitude/1000, 1)   at(1, 3). 
    print "Apoapsis(km):" + round(ship:apoapsis/1000, 1)   at(1, 4). 
    print "TimeToApoapsis(s):" + round(eta:apoapsis)   at(1, 5).
    print "Periapsis(km):" + round(ship:periapsis/1000, 1)   at(1, 6).
    print "Aerodynamical pressure(kPa): " + round(ship:q*constant:atmtokpa, 3)  at(1, 7).
    print "Mass(kg): " + round(ship:mass*1000,1)   at(1, 8).
    wait 0.5. 
}