// Settings
set dlng to 88.
lock shipLatlng to ship:geoposition.
set runmode to 1.
until false {
  //Deorbit
  if runmode = 1 {
    print dlng.
    lock steering to retrograde.
    wait until shipLatlng:lng > dlng and shipLatlng:lng < dlng + 2.
    wait 0.
    lock steering to retrograde.
    rcs on.
    wait 5.
    lock throttle to 1.

    wait until ship:periapsis < 40000.
     wait 0.
     lock throttle to 0.
     wait 20.
     stage.
     set runmode to 2.
  }

  //Atmosphere descent and splashdown
  if runmode = 2 {
   wait until ship:altitude < 70000.
   lock steering to ship:srfretrograde.
   print "We are in atmosphere!".
  

   wait until ship:altitude < 6800.
   stage.
   print "Drogue chutes deployed!".

   wait until ship:altitude < 1550.
   stage.
   wait 1.
   toggle ag8.
   print "Main chutes deployed!".

   wait until ship:status = "Landed".
   print "We landed!".
  }
}