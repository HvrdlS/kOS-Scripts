clearscreen.
until false { 
    print "Speed(km/h):" + round(ship:velocity:surface:mag*3.6, 2)   at(1, 2). 
    print "Altitude(km):" + round(ship:altitude/1000, 1)   at(1, 3). 
    print "Apoapsis(km):" + round(ship:apoapsis/1000, 1)   at(1, 4). 
    print "TimeToApoapsis(s):":padRight(20) + round(eta:apoapsis, 0) at(1, 5).
    print "Periapsis(km):" + round(ship:periapsis/1000, 1)   at(1, 6).
    print "Fuel(kg):" + round(stage:liquidfuel*5, 1)   at(1, 7).
    print "Oxidizer(kg):" + round(stage:oxidizer*5, 1)   at(1, 8).
    print "Thrust(kn):" + round(ship:availablethrust, 1)    at(1, 9).
    print "Aerodynamical pressure(kPa): " + round(ship:q*constant:atmtokpa, 3)  at(1, 10).
    print "Rocket Mass(kg): " + round(ship:mass*1000,1)   at(1, 11).
    wait 0.5. 
}