  PROGRAM
!  QUE PASA CON "Fixed" DE UNA COLUMNA.
!
!  BrowseGrid ignora el tilde "Fixed" del formateador: nunca lee
!  PROPLIST:Fixed. Antes de leerlo hay que saber dos cosas, y ninguna se
!  deduce del codigo: si la propiedad contesta por columna, y con que
!  modificador la escribe Clarion en el FORMAT - que es lo que el
!  formateador graba cuando se tilda la casilla.
!
!  Asi que se hace al reves: se la PONE por codigo y se lee el FORMAT que
!  Clarion regenera. Eso contesta las dos de una sola corrida.
  MAP
Main PROCEDURE
  END
  INCLUDE('EQUATES.CLW'),ONCE

  CODE
  Main

Main PROCEDURE
Q     QUEUE
Uno     STRING(20)
Dos     STRING(20)
Tres    STRING(20)
Cuatro  STRING(20)
      END
Win   WINDOW('FixedTest'),AT(,,420,140),SYSTEM,GRAY,TIMER(50)
        LIST,AT(4,4,412,112),USE(?L),FROM(Q),|
          FORMAT('60L(2)|M~Uno~60L(2)|M~Dos~60L(2)|M~Tres~60L(2)|M~Cuatro~')
      END
i     LONG
ticks LONG
s     CSTRING(500)
  CODE
  Q.Uno = 'a' ; Q.Dos = 'b' ; Q.Tres = 'c' ; Q.Cuatro = 'd' ; ADD(Q)
  OPEN(Win)

  s = 'FORMAT inicial: [' & CLIP(?L{PROP:Format}) & ']'
  PUTINI('fixed','r1',CLIP(s),'D:\Works_VS\TemplateMaker\examples\BrowseGrid\fixedtest.ini')

  s = 'Fixed leido de fabrica:'
  LOOP i = 1 TO 4
    s = CLIP(s) & ' c' & i & '=' & ?L{PROPLIST:Fixed,i}
  END
  PUTINI('fixed','r2',CLIP(s),'D:\Works_VS\TemplateMaker\examples\BrowseGrid\fixedtest.ini')

!  Se la ponemos a las dos primeras.
  ?L{PROPLIST:Fixed,1} = TRUE
  ?L{PROPLIST:Fixed,2} = TRUE

  s = 'Fixed releido:'
  LOOP i = 1 TO 4
    s = CLIP(s) & ' c' & i & '=' & ?L{PROPLIST:Fixed,i}
  END
  PUTINI('fixed','r3',CLIP(s),'D:\Works_VS\TemplateMaker\examples\BrowseGrid\fixedtest.ini')

  s = 'FORMAT regenerado: [' & CLIP(?L{PROP:Format}) & ']'
  PUTINI('fixed','r4',CLIP(s),'D:\Works_VS\TemplateMaker\examples\BrowseGrid\fixedtest.ini')

  Win{PROP:Text} = 'FixedTest listo'
  ACCEPT
    IF EVENT() = EVENT:Timer
      ticks += 1
      IF ticks > 4 THEN POST(EVENT:CloseWindow).
    END
  END
  RETURN
