        stage.
        wait 0.2.
        stage.
        wait 0.1.
        lock steering to srfprograde.
        lock throttle to 1.
        print "Dragon Escape Initiated".
       
        wait until ship:maxthrust < 0.01.
        print "Super Draco Engines Burnout".
        print "Heading to apoapsis".
        set rm to 3.

    //Apoapsis and cargo trunk separation
    wait 0.
    if rm = 3 {
       wait until ship:altitude > 20000.
       stage.
       print "Cargo Trunk Separation".
       wait 0.1.
       lock steering to srfretrograde.
       set rm to 4.
    }

    //Chutes deploying and splashdown
    if rm = 4 {
      wait until ship:altitude < 2000.
      stage.
      print "Drogue Chutes Deploy".

      wait until ship:altitude < 1000.
      stage.
      print "Main Chutes Deploy".
      wait 1.
      toggle ag8.
      unlock steering.

      wait until ship:status = "Splashed".
      print "Crew Dragon has Landed".
    }