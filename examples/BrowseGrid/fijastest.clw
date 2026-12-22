  PROGRAM
!  LA CUENTA DE COLUMNAS FIJAS, contra PROPLIST de verdad.
!
!  El motor congela una FRANJA izquierda: recibe CUANTAS unidades, no cuales.
!  Asi que el template tiene que contar las marcadas de la izquierda y seguidas,
!  y en formato agrupado contar GRUPOS. El cierre del ultimo grupo y el corte de
!  la racha son faciles de errar por uno, y eso no se ve leyendo.
!
!  Esto corre el MISMO algoritmo que BG:Frozen sobre dos LIST reales -uno plano
!  y uno agrupado- con varios patrones de Fixed, y compara contra lo esperado.
  MAP
Main PROCEDURE
Contar PROCEDURE(LONG pFeq,LONG pGrouped),LONG
  END
  INCLUDE('EQUATES.CLW'),ONCE

  CODE
  Main

Contar PROCEDURE(LONG pFeq,LONG pGrouped)
c    LONG,AUTO
ex   LONG,AUTO
fld  LONG,AUTO
fx   LONG,AUTO
grp  LONG,AUTO
prev LONG,AUTO
nf   LONG,AUTO
any  LONG,AUTO
run  LONG,AUTO
gfix LONG,AUTO
gn   LONG,AUTO
  CODE
  nf = 0 ; any = 0 ; run = 1 ; prev = -9999 ; gfix = 0 ; gn = 0
  LOOP c = 1 TO 512
    ex = pFeq{PROPLIST:Exists,c}
    IF ~ex THEN BREAK.
    fld = pFeq{PROPLIST:FieldNo,c}
    IF ~fld THEN CYCLE.
    IF pFeq{PROPLIST:Width,c} < 1 THEN CYCLE.
    fx = CHOOSE(pFeq{PROPLIST:Fixed,c} = 1,1,0)
    IF fx THEN any = 1.
    IF pGrouped
      grp = pFeq{PROPLIST:GroupNo,c}
      IF grp <> prev OR ~grp
        IF gn
          IF gfix AND run
            nf += 1
          ELSE
            run = 0
          END
        END
        prev = grp
        gfix = 0
        gn  += 1
      END
      IF fx THEN gfix = 1.
      CYCLE
    END
    IF fx AND run
      nf += 1
    ELSE
      run = 0
    END
  END
  IF pGrouped AND gn AND gfix AND run THEN nf += 1.
  IF ~any THEN nf = -1.                                       ! -1 = nadie marco: mandaria el prompt
  RETURN nf

Main PROCEDURE
Q     QUEUE
Uno     STRING(12)
Dos     STRING(12)
Tres    STRING(12)
Cuatro  STRING(12)
      END
Win   WINDOW('FijasTest'),AT(,,520,200),SYSTEM,GRAY,TIMER(50)
        LIST,AT(4,4,512,80),USE(?P),FROM(Q),|
          FORMAT('60L(2)|M~Uno~60L(2)|M~Dos~60L(2)|M~Tres~60L(2)|M~Cuatro~')
        LIST,AT(4,88,512,80),USE(?A),FROM(Q),|
          FORMAT('[60L(2)~Uno~60L(2)~Dos~]|M~Grupo A~[60L(2)~Tres~60L(2)~Cuatro~]|M~Grupo B~')
      END
i     LONG
ticks LONG
s     CSTRING(400)
INI   EQUATE('D:\Works_VS\TemplateMaker\examples\BrowseGrid\fijastest.ini')
fmtP  CSTRING(200)
fmtA  CSTRING(200)

  CODE
  Q.Uno = 'a' ; Q.Dos = 'b' ; Q.Tres = 'c' ; Q.Cuatro = 'd' ; ADD(Q)
  OPEN(Win)
  fmtP = ?P{PROP:Format}
  fmtA = ?A{PROP:Format}
!  Se puede APAGAR la propiedad? Es lo que rompio la primera version.
  ?P{PROPLIST:Fixed,1} = TRUE
  s = 'puesta en TRUE da [' & ?P{PROPLIST:Fixed,1} & ']'
  ?P{PROPLIST:Fixed,1} = FALSE
  s = CLIP(s) & ', puesta en FALSE da [' & ?P{PROPLIST:Fixed,1} & ']'
  PUTINI('fijas','a_apagar',CLIP(s),INI)

!  Primero: tomo el formato agrupado? Si GroupNo da 0 en todas, la sintaxis
!  del FORMAT esta mal y lo demas no significa nada.
  s = 'GroupNo del agrupado:'
  LOOP i = 1 TO 4
    s = CLIP(s) & ' c' & i & '=' & ?A{PROPLIST:GroupNo,i}
  END
  PUTINI('fijas','a_grupos',CLIP(s),INI)

  DO Limpiar
  PUTINI('fijas','plano_ninguna',  'da ' & Contar(?P,0) & '  espera -1', INI)
  DO Limpiar ; ?P{PROPLIST:Fixed,1} = TRUE ; ?P{PROPLIST:Fixed,2} = TRUE
  PUTINI('fijas','plano_1y2',      'da ' & Contar(?P,0) & '  espera 2',  INI)
  DO Limpiar ; ?P{PROPLIST:Fixed,2} = TRUE
  PUTINI('fijas','plano_solo2',    'da ' & Contar(?P,0) & '  espera 2',  INI)   ! Clarion fija tambien la 1
  DO Limpiar
  LOOP i = 1 TO 4 ; ?P{PROPLIST:Fixed,i} = TRUE ; END
  PUTINI('fijas','plano_todas',    'da ' & Contar(?P,0) & '  espera 4',  INI)

  DO Limpiar
  PUTINI('fijas','grupo_ninguna',  'da ' & Contar(?A,1) & '  espera -1', INI)
  DO Limpiar ; ?A{PROPLIST:Fixed,1} = TRUE
  PUTINI('fijas','grupo_c1',       'da ' & Contar(?A,1) & '  espera 1',  INI)
  DO Limpiar ; ?A{PROPLIST:Fixed,1} = TRUE ; ?A{PROPLIST:Fixed,3} = TRUE
  PUTINI('fijas','grupo_c1yc3',    'da ' & Contar(?A,1) & '  espera 2',  INI)
  DO Limpiar ; ?A{PROPLIST:Fixed,3} = TRUE
  PUTINI('fijas','grupo_solo_c3',  'da ' & Contar(?A,1) & '  espera 2',  INI)   ! idem, y por grupos enteros
  DO Limpiar
  LOOP i = 1 TO 4 ; ?A{PROPLIST:Fixed,i} = TRUE ; END
  PUTINI('fijas','grupo_todas',    'da ' & Contar(?A,1) & '  espera 2',  INI)

!  LA PREGUNTA DE FONDO: marcar SOLO la segunda, que deja?
  DO Limpiar
  ?P{PROPLIST:Fixed,2} = TRUE
  s = 'marco solo c2 ->'
  LOOP i = 1 TO 4
    s = CLIP(s) & ' c' & i & '=[' & ?P{PROPLIST:Fixed,i} & ']'
  END
  PUTINI('fijas','z_solo_c2_deja',CLIP(s),INI)
  PUTINI('fijas','z_solo_c2_format','[' & CLIP(?P{PROP:Format}) & ']',INI)
  DO Limpiar
  ?A{PROPLIST:Fixed,3} = TRUE
  s = 'agrupado, marco solo c3 ->'
  LOOP i = 1 TO 4
    s = CLIP(s) & ' c' & i & '=[' & ?A{PROPLIST:Fixed,i} & ']'
  END
  PUTINI('fijas','z_grupo_solo_c3_deja',CLIP(s),INI)
  Win{PROP:Text} = 'FijasTest listo'
  ACCEPT
    IF EVENT() = EVENT:Timer
      ticks += 1
      IF ticks > 4 THEN POST(EVENT:CloseWindow).
    END
  END
  RETURN

Limpiar ROUTINE
!  Poner la propiedad en FALSE no alcanzaba: los casos "una sola, y no la
!  primera" repetian el resultado del anterior. Reponer el FORMAT entero
!  reconstruye las columnas y si limpia.
  ?P{PROP:Format} = fmtP
  ?A{PROP:Format} = fmtA
