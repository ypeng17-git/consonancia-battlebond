#===============================================================================
#                              Script : NameBox (ver. 4)
#                              Autor : Bezier
#                              Modificado por: dracrixco y  DPertierra
#-------------------------------------------------------------------------------
#  Muestra un cuadro de texto auxiliar encima del cuadro de dialogos.
#  Para usarlo, escribir en un cuadro de script el siguiente código:
#     NameBox.load('Nombre')
#  Desde la versión 4, se recomienda pasar el texto usando comillas simples
#  para poder parsear comandos. Los comandos que están implementados son:
#     NameBox.load('\PN')     # Muestra el nombre del jugador
#     NameBox.load('\v[n]')   # Muestra el contenido de la variable n
#-------------------------------------------------------------------------------
# - UPDATES -
# 23/02/21 -> Versión 2
#   Muestra el nombre del personaje si se le pasa /PN como nombre a mostrar
# 09/03/21 -> Versión 3
#   Usa el mismo WindowSkin que la caja de mensajes para borde del cuadro
#     Créditos por feedback: Pokémon Ultimate (Twitter: @Pkmn_Ultimate)
# 17/06/21 -> Versión 4
#   Parsea comandos versión 1. Debe escribirse con comillas simples
#     Muestra el nombre del personaje con si se pasa '\PN'
#     Muestra el nombre de la variable si se pasa '\v[num]' siendo num el
#       número de la variable que se desea mostrar
#     Créditos por feedback: Ravel
#
#-------------------------------------------------------------------------------
#  Paso 1: ¿Cómo integrarlo?
#
#  Editar la función Kernel.pbMessageDisplay del script Messages:
#
#  Añadir esta línea mas o menos a mitad de la función
#     (busca el comentario con muchas # como referencia)
#  [...]
#  ########## Show text #############################
#  NameBox.show(msgwindow) # <- Añadir esta línea para mostrar el NameBox.
#  msgwindow.text=text
#  [...]
#
#  Y esta otra linea antes de terminar la función
#  [...]
#  end
#    NameBox.hide # <- Añadir esta línea para ocultar el NameBox junto con el cuadro de texto
#    return ret
#  end
#  [...]
#
#-------------------------------------------------------------------------------
#  Paso 2: ¿Cómo se usa?
#
#  Hacer el cambio del Paso 1.
#  Cambiar el nombre de la skin a usar NAMEBOXWINSKIN (más abajo)
#
#  Para usarlo en un evento tan solo hay que llamar al script:
#     NameBox.load("Nombre")
#
#  Esto creará un cuadro con el texto "Nombre" y se mostrará encima del cuadro
#  de dialogo cada vez que se escriba un texto, hasta que se desactive.
#
#  Para desactivarlo, llamar al script:
#     NameBox.dispose
#
#  Si se quiere poner color a un personaje, tan solo hay que añadir una entrada
#  en la lista NPCCOLORS (más abajo) con el nombre del personaje y
#  los colores para la base y la sombra del texto.
#
#-------------------------------------------------------------------------------
#  Paso 3: Compatibilidades (Opcional)
#
#  Si se está usando el script de comandos de JESS, que muestra un cuadro
#  similar a este, hay que editar este script en vez del de Messages para que
#  todos los textos que existan en eventos ya programados sean compatibles.
#  Del mismo modo que en el Paso 1, hay que añadir la llamada al NameBox en la
#  función Kernel.pbMessageDisplay.
#  Si no se encuentra el comentario:
#      ########## Show text #############################
#  habrá que buscar la línea:
#      msgwindow.text=text
#  y hacer la llamada a NameBox antes de asignar el texto:
#
#  [...]
#  atTop=(msgwindow.y==0)
#  NameBox.show(msgwindow) # <- Añadir esta línea para mostrar el NameBox.
#  msgwindow.text=text
#  [...]
#
#  Y esta otra linea antes de terminar la función
#  [...]
#  end
#    NameBox.hide # <- Añadir esta línea para ocultar el NameBox junto con el cuadro de texto
#    return ret
#  end
#  [...]
#===============================================================================

module NameBox

  # Nombre de la skin para el cuadro en "Graphics/Windowskins"
  NAMEBOXWINSKIN = "speech hgss 1"

  # Posición del NameBox en pantalla
  NAMEBOX_X = 14
  NAMEBOX_Y = 228 # + 5
  NAMEBOX_Z = 999
  NAMEBOX_IN_TOP = true

  # IMPORTANTCHARACTER está pensado para las personas que piensen usar el sistema 
  # de traducción de essentials, en caso contrario, ignorar.
  IMPORTANTCHARACTER = {
    # "Nombre" = \_INTL("Nombre")
  }

  #CHARACTERNAMES funciona igual que "IMPORTANTCHARACTER", pero esta enfocado a 
  #nombres comunes, como profesiones o roles.
  #NameBox.CHARACTERNAMES puede aceptar un segundo parametro para sacarle provecho
  #a CHARACTERNAMES, por ejemplo, en vez de tener.
  # IMPORTANTCHARACTER = {
  #  "Recluta 1" = _INTL("Recluta 1")
  #  "Recluta 2" = _INTL("Recluta 2")
    # ...
  #  "Recluta N" = _INTL("Recluta N")
  #}
  #Solo necesitas
  #IMPORTANTCHARACTER = {
  #  "Recluta" = \_INTL("Recluta")
  #}


  CHARACTERNAMES = {
    # "Nombre" = \_INTL("Nombre")
  }

  # Colores asociados a cada personaje
  NPCCOLORS = {
    # "Nombre" => [ColorBase, Sombra]
    "Prof. Margarita" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lt. Surge" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Marcial" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Brock" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Misty" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Petra" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lira" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Tris" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Tricia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Trini" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Nanci" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Cintia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Chico Punk" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Chica Punk" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Nereida" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Antón" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Alik" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Serra" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Néstor" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Araceli" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Judith" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Delos" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lem" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sonia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Cathy" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Blanca" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Francine" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Fan de Francine" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Israel" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Niño" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Roco" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Científico Enmascarado" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Montañero Enmascarado" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Candela" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Camus" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Chris" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Malta" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Millo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Zeo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Maíz" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Erika" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Paolo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Cristi" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Blaine" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Rizzo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Aloe" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lino" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Ciprián" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gerania" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Elaine" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Morti" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Corelia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Bruno" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Yasmina" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Maiza" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gardenia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Tileo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sófora" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Dreo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Acromo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Agatha" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Alistair" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lima" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Fantina" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Hiedra" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Bel" => [Color.new(255,255,255), Color.new(115,115,115)],
    "e-Nigma" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Fuco" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mayla" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Vito" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Leti" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Blasco" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Aura" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Norman" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Chase" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mento" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Junco" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Inverna" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Brega" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Naboru" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Grusha" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Fredo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Beatrice" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Nívea" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Iris" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Tristana" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Drácena" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Iris (Campeona)" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Yakón" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Quinoa" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Acerón" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Aza" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Hela" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Percy" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Alana" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Narciso" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Plubio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Kahili" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Nerio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Tilo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Fausto" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Anís" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Débora" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lorelei" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Violeta" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Denio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Koga" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sachiko" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Zarala" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Fátima" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Cheren" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Liza" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lucho" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Édel" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Pokécolector Enmascarado" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Pokéfan Enmascarado" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Rina" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Amaro" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Aníbal" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Kalm" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lulú" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Malva" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Laureano" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Erico" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Melo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Liam" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Brais" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Hesperio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Rika" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Handsome" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Destra" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lectro" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Científico Break" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Científica Break" => [Color.new(255,255,255), Color.new(115,115,115)],
    "IA Albora" => [Color.new(255,255,255), Color.new(115,115,115)],
    "IA Turo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sera" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Pola" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Pegaso" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mencía" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Noa" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Damián" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Ságita" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Cayena" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sixto" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Henzo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Valeria" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Ástrid" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sally" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Prof. Ciprés" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Tuli" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Camila" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Hoja" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Coro" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mananti" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Kiawe" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gaia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Karateka Break" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Chica Guay Break" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Pokéfan Break" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gabriel Oak" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lario" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Azul" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Rojo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "¿Samina?" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Samina" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lylia" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gladio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Alecrán" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gus" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Prof. Kukui" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Eusine" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Kaudan" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Pokécolector" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Kendra" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Voz Teléfono" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Matís" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Bulgur" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Valente" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lionel" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Roy" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Maya" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lirio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Ariana" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Olano" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mel" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Galano" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Morris" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sémola" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Profesora" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Director" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Preescolar" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gama" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Dracón" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lotto" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Bruno (Alto Mando)" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Beni" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Xana" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Trovato" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Berto" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Victor" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Roxy" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Sabrina" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Corin" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Cass" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Juliana" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Karen" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mirto" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Guayo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Dianta" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Serena" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Eco" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lance" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Plata" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Máximo" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Catleya" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Kokuran" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Gloria" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Paul" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Giovanni" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Magno" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Aquiles" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Helio" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Ghechis" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Lysson" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Guzmán" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Rose" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Volus" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Trace" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Ash" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Mostaz" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Peony" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Denis" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Nerina" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Aroa" => [Color.new(255,255,255), Color.new(115,115,115)],
    "Levi" => [Color.new(255,255,255), Color.new(115,115,115)],
  }

  # Si esto está en true el cuadro del nombre del NPC será del mismo estilo que el cuadro de texto elegido
  # Si quieren cambiar este comportamiento y definir un skin específico para cada nombre, entonces hay que cambiar la siguiente constante a false
  USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX = false

  # Si USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX es false, entonces se usarán los siguientes skins para los NPCs
  # Si no se encuentra al NPC en este listado se usará el mismo Skin que hay para las text box
  NAMEBOX_WINDOW_SKINS_FOR_NPC = {
    "Prof. Margarita" => "balloon_name_base",
    "Lt. Surge" => "balloon_name_base",
    "Marcial" => "balloon_name_base",
    "Brock" => "balloon_name_base",
    "Misty" => "balloon_name_base",
    "Petra" => "balloon_name_base",
    "Lira" => "balloon_name_base",
    "Tris" => "balloon_name_base",
    "Tricia" => "balloon_name_base",
    "Trini" => "balloon_name_base",
    "Nanci" => "balloon_name_base",
    "Cintia" => "balloon_name_base",
    "Chico Punk" => "balloon_name_base",
    "Chica Punk" => "balloon_name_base",
    "Nereida" => "balloon_name_base",
    "Antón" => "balloon_name_base",
    "Alik" => "balloon_name_base",
    "Serra" => "balloon_name_base",
    "Néstor" => "balloon_name_base",
    "Araceli" => "balloon_name_base",
    "Judith" => "balloon_name_base",
    "Delos" => "balloon_name_base",
    "Lem" => "balloon_name_base",
    "Sonia" => "balloon_name_base",
    "Cathy" => "balloon_name_base",
    "Blanca" => "balloon_name_base",
    "Francine" => "balloon_name_base",
    "Fan de Francine" => "balloon_name_base",
    "Israel" => "balloon_name_base",
    "Niño" => "balloon_name_base",
    "Roco" => "balloon_name_base",
    "Científico Enmascarado" => "balloon_name_base",
    "Montañero Enmascarado" => "balloon_name_base",
    "Candela" => "balloon_name_base",
    "Camus" => "balloon_name_base",
    "Chris" => "balloon_name_base",
    "Malta" => "balloon_name_base",
    "Millo" => "balloon_name_base",
    "Zeo" => "balloon_name_base",
    "Maíz" => "balloon_name_base",
    "Erika" => "balloon_name_base",
    "Paolo" => "balloon_name_base",
    "Cristi" => "balloon_name_base",
    "Blaine" => "balloon_name_base",
    "Rizzo" => "balloon_name_base",
    "Aloe" => "balloon_name_base",
    "Lino" => "balloon_name_base",
    "Ciprián" => "balloon_name_base",
    "Gerania" => "balloon_name_base",
    "Elaine" => "balloon_name_base",
    "Morti" => "balloon_name_base",
    "Corelia" => "balloon_name_base",
    "Bruno" => "balloon_name_base",
    "Yasmina" => "balloon_name_base",
    "Maiza" => "balloon_name_base",
    "Gardenia" => "balloon_name_base",
    "Tileo" => "balloon_name_base",
    "Sófora" => "balloon_name_base",
    "Dreo" => "balloon_name_base",
    "Acromo" => "balloon_name_base",
    "Agatha" => "balloon_name_base",
    "Alistair" => "balloon_name_base",
    "Lima" => "balloon_name_base",
    "Fantina" => "balloon_name_base",
    "Hiedra" => "balloon_name_base",
    "Bel" => "balloon_name_base",
    "e-Nigma" => "balloon_name_base",
    "Fuco" => "balloon_name_base",
    "Mayla" => "balloon_name_base",
    "Vito" => "balloon_name_base",
    "Leti" => "balloon_name_base",
    "Blasco" => "balloon_name_base",
    "Aura" => "balloon_name_base",
    "Norman" => "balloon_name_base",
    "Chase" => "balloon_name_base",
    "Mento" => "balloon_name_base",
    "Junco" => "balloon_name_base",
    "Inverna" => "balloon_name_base",
    "Brega" => "balloon_name_base",
    "Naboru" => "balloon_name_base",
    "Grusha" => "balloon_name_base",
    "Fredo" => "balloon_name_base",
    "Beatrice" => "balloon_name_base",
    "Nívea" => "balloon_name_base",
    "Iris" => "balloon_name_base",
    "Tristana" => "balloon_name_base",
    "Drácena" => "balloon_name_base",
    "Iris (Campeona)" => "balloon_name_base",
    "Yakón" => "balloon_name_base",
    "Quinoa" => "balloon_name_base",
    "Acerón" => "balloon_name_base",
    "Aza" => "balloon_name_base",
    "Hela" => "balloon_name_base",
    "Percy" => "balloon_name_base",
    "Alana" => "balloon_name_base",
    "Narciso" => "balloon_name_base",
    "Plubio" => "balloon_name_base",
    "Kahili" => "balloon_name_base",
    "Nerio" => "balloon_name_base",
    "Tilo" => "balloon_name_base",
    "Fausto" => "balloon_name_base",
    "Anís" => "balloon_name_base",
    "Débora" => "balloon_name_base",
    "Lorelei" => "balloon_name_base",
    "Violeta" => "balloon_name_base",
    "Denio" => "balloon_name_base",
    "Koga" => "balloon_name_base",
    "Sachiko" => "balloon_name_base",
    "Zarala" => "balloon_name_base",
    "Fátima" => "balloon_name_base",
    "Cheren" => "balloon_name_base",
    "Liza" => "balloon_name_base",
    "Lucho" => "balloon_name_base",
    "Édel" => "balloon_name_base",
    "Pokécolector Enmascarado" => "balloon_name_base",
    "Pokéfan Enmascarado" => "balloon_name_base",
    "Rina" => "balloon_name_base",
    "Amaro" => "balloon_name_base",
    "Aníbal" => "balloon_name_base",
    "Kalm" => "balloon_name_base",
    "Lulú" => "balloon_name_base",
    "Malva" => "balloon_name_base",
    "Laureano" => "balloon_name_base",
    "Erico" => "balloon_name_base",
    "Melo" => "balloon_name_base",
    "Liam" => "balloon_name_base",
    "Brais" => "balloon_name_base",
    "Hesperio" => "balloon_name_base",
    "Rika" => "balloon_name_base",
    "Handsome" => "balloon_name_base",
    "Destra" => "balloon_name_base",
    "Lectro" => "balloon_name_base",
    "Científico Break" => "balloon_name_base",
    "Científica Break" => "balloon_name_base",
    "IA Albora" => "balloon_name_base",
    "IA Turo" => "balloon_name_base",
    "Sera" => "balloon_name_base",
    "Pola" => "balloon_name_base",
    "Pegaso" => "balloon_name_base",
    "Mencía" => "balloon_name_base",
    "Noa" => "balloon_name_base",
    "Damián" => "balloon_name_base",
    "Ságita" => "balloon_name_base",
    "Cayena" => "balloon_name_base",
    "Sixto" => "balloon_name_base",
    "Henzo" => "balloon_name_base",
    "Valeria" => "balloon_name_base",
    "Ástrid" => "balloon_name_base",
    "Sally" => "balloon_name_base",
    "Prof. Ciprés" => "balloon_name_base",
    "Tuli" => "balloon_name_base",
    "Camila" => "balloon_name_base",
    "Hoja" => "balloon_name_base",
    "Coro" => "balloon_name_base",
    "Mananti" => "balloon_name_base",
    "Kiawe" => "balloon_name_base",
    "Gaia" => "balloon_name_base",
    "Karateka Break" => "balloon_name_base",
    "Chica Guay Break" => "balloon_name_base",
    "Pokéfan Break" => "balloon_name_base",
    "Gabriel Oak" => "balloon_name_base",
    "Lario" => "balloon_name_base",
    "Azul" => "balloon_name_base",
    "Rojo" => "balloon_name_base",
    "¿Samina?" => "balloon_name_base",
    "Samina" => "balloon_name_base",
    "Lylia" => "balloon_name_base",
    "Gladio" => "balloon_name_base",
    "Alecrán" => "balloon_name_base",
    "Gus" => "balloon_name_base",
    "Prof. Kukui" => "balloon_name_base",
    "Eusine" => "balloon_name_base",
    "Kaudan" => "balloon_name_base",
    "Pokécolector" => "balloon_name_base",
    "Kendra" => "balloon_name_base",
    "Voz Teléfono" => "balloon_name_base",
    "Matís" => "balloon_name_base",
    "Bulgur" => "balloon_name_base",
    "Valente" => "balloon_name_base",
    "Lionel" => "balloon_name_base",
    "Roy" => "balloon_name_base",
    "Maya" => "balloon_name_base",
    "Lirio" => "balloon_name_base",
    "Ariana" => "balloon_name_base",
    "Olano" => "balloon_name_base",
    "Mel" => "balloon_name_base",
    "Galano" => "balloon_name_base",
    "Morris" => "balloon_name_base",
    "Sémola" => "balloon_name_base",
    "Profesora" => "balloon_name_base",
    "Director" => "balloon_name_base",
    "Preescolar" => "balloon_name_base",
    "Gama" => "balloon_name_base",
    "Dracón" => "balloon_name_base",
    "Lotto" => "balloon_name_base",
    "Bruno (Alto Mando)" => "balloon_name_base",
    "Beni" => "balloon_name_base",
    "Xana" => "balloon_name_base",
    "Trovato" => "balloon_name_base",
    "Berto" => "balloon_name_base",
    "Victor" => "balloon_name_base",
    "Roxy" => "balloon_name_base",
    "Sabrina" => "balloon_name_base",
    "Corin" => "balloon_name_base",
    "Cass" => "balloon_name_base",
    "Juliana" => "balloon_name_base",
    "Karen" => "balloon_name_base",
    "Mirto" => "balloon_name_base",
    "Guayo" => "balloon_name_base",
    "Dianta" => "balloon_name_base",
    "Serena" => "balloon_name_base",
    "Eco" => "balloon_name_base",
    "Lance" => "balloon_name_base",
    "Plata" => "balloon_name_base",
    "Máximo" => "balloon_name_base",
    "Catleya" => "balloon_name_base",
    "Kokuran" => "balloon_name_base",
    "Gloria" => "balloon_name_base",
    "Paul" => "balloon_name_base",
    "Giovanni" => "balloon_name_base",
    "Magno" => "balloon_name_base",
    "Aquiles" => "balloon_name_base",
    "Helio" => "balloon_name_base",
    "Ghechis" => "balloon_name_base",
    "Lysson" => "balloon_name_base",
    "Guzmán" => "balloon_name_base",
    "Rose" => "balloon_name_base",
    "Volus" => "balloon_name_base",
    "Trace" => "balloon_name_base",
    "Ash" => "balloon_name_base",
    "Mostaz" => "balloon_name_base",
    "Peony" => "balloon_name_base",
    "Denis" => "balloon_name_base",
    "Nerina" => "balloon_name_base",
    "Aroa" => "balloon_name_base",
    "Levi" => "balloon_name_base",
  }

  # Carga el NameBox con el nombre indicado pero no lo deja visible
  # Se hará visible cuando se muestre un cuadro de diálogo

  def self.load(name, number = nil)
      @currentName = name.clone
      @currentName = IMPORTANTCHARACTER[name] if IMPORTANTCHARACTER[name]
      @currentName = CHARACTERNAMES[name] if CHARACTERNAMES[name]
      @currentName += " #{number}" if number
      # Parseo antiguo para mostrar el nombre de personaje
      @currentName.gsub!(/\\pn/i,  $player.name) if $player
      # Parseo nuevo para mostrar el nombre de personaje
      @currentName.gsub!(/\\[Pp][Nn]/,$player.name) if $player
      # Parsea la variable con el formato '\v[n]'
      @currentName.gsub!(/\\v\[([0-9]+)\]/i) { $game_variables[$1.to_i] }
      # Temas relacionados al genero
      @currentName.gsub!(/\\@a/i,"a") if $player&.female?
      @currentName.gsub!(/\\@a/i,"") if $player&.male?
      @currentName.gsub!(/\\@/i,"a") if $player&.female?
      @currentName.gsub!(/\\@/i,"o") if $player&.male?
      @currentName.gsub!(/\\&/i,"o") if $player&.female?
      @currentName.gsub!(/\\&/i,"a") if $player&.male?
      @namebox&.dispose
      @namebox = Window_AdvancedTextPokemon.new(@currentName)
      @namebox.visible = true

      if USE_TEXT_WINDOW_SKIN_FOR_NAMEBOX
        # Usa la skin de la caja de mensajes para el cuadro del namebox
        # Cambio realizado por Pokémon Ultimate
        @namebox.setSkin(MessageConfig.pbGetSpeechFrame)
      else
        skin = NAMEBOX_WINDOW_SKINS_FOR_NPC[@currentName] || MessageConfig.pbGetSpeechFrame
        @namebox.setSkin("Graphics/Windowskins/#{skin}")
      end

      @namebox.resizeToFit(@namebox.text, Graphics.width)
      @namebox.x = NAMEBOX_X
      @namebox.y = NAMEBOX_Y
      @namebox.z = NAMEBOX_Z if NAMEBOX_IN_TOP
      setTextColor
  end

  # Muestra el NameBox (Debe estár integrada la llamada del Paso 1)
  def self.show(msgwindow)
    return unless @namebox && msgwindow

    @namebox.viewport = msgwindow.viewport
    @namebox.z = msgwindow.z
    @namebox.visible = true
  end

  # Oculta el NameBox pero no lo destruye, para que se muestre junto al próximo texto
  def self.hide
    @namebox.visible = false if @namebox
  end

  # Destruye el NameBox para que no se muestre con el siguiente texto
  def self.dispose
    @namebox&.dispose
    @namebox = nil
  end

  # Devuelve si el NameBox está activo
  def self.isEnabled?
    @namebox != nil
  end

  # Función interna que cambia el color del texto asociado al nombre actual
  def self.setTextColor()
    return unless @namebox

    colors = NPCCOLORS[@currentName] || getDefaultTextColors(@namebox.windowskin)

    @namebox.baseColor = colors[0]
    @namebox.shadowColor = colors[1]

    # Es necesario actualizar el texto para que repinte con los colores nuevos
    @namebox.text = @currentName
  end
end