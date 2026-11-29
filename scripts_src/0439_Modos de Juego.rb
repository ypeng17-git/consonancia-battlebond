class Scene_DifficultyMode
  def initialize
    @mode_index = 0
    @sprites = {}
    @modes = ["Modo Normal", "Modo Radical"]
    create_sprites
    main_loop
    dispose_sprites
  end

  def create_sprites
    @sprites["background"] = Sprite.new
    @sprites["background"].bitmap = Bitmap.new("Graphics/Pictures/Background")
    update_mode_sprites
  end

  def update_mode_sprites
    # Eliminar todos los sprites visibles excepto el fondo
    @sprites.keys.each do |key|
      next if key == "background"
      @sprites[key].dispose if @sprites[key].is_a?(Sprite)
      @sprites.delete(key)
    end

    # Solo crear el sprite correspondiente al modo seleccionado
    selected_mode = @modes[@mode_index]
    @sprites[selected_mode] = Sprite.new
    @sprites[selected_mode].bitmap = Bitmap.new("Graphics/Pictures/#{selected_mode}")
    @sprites[selected_mode].z = 800
  end

  def main_loop
    loop do
      Graphics.update
      Input.update
      update_main_selection
      break if @menu_terminated # Sale cuando se selecciona un modo
    end
  end

  def update_main_selection
    if Input.trigger?(Input::UP)
      pbPlayCursorSE
      @mode_index = (@mode_index - 1) % 2
      update_mode_sprites
    elsif Input.trigger?(Input::DOWN)
      pbPlayCursorSE
      @mode_index = (@mode_index + 1) % 2
      update_mode_sprites
    elsif Input.trigger?(Input::C)
      pbPlayDecisionSE
      selected_mode = @modes[@mode_index]
      confirm = Kernel.pbMessage("¿Seleccionar #{selected_mode}?", ["Sí", "No"], 2)
      if confirm == 0  # El jugador eligió "Sí"
        case @mode_index
        when 0
          $game_switches[99] = true   # Activar "Modo Normal"
          $game_switches[100] = false # Desactivar "Modo Radical"
        when 1
          $game_switches[99] = false  # Desactivar "Modo Normal"
          $game_switches[100] = true  # Activar "Modo Radical"
        end
        cerrar_menu
      else
        pbPlayCancelSE  # Sonido opcional al cancelar
      end
    elsif Input.trigger?(Input::X) # Bloquear la tecla "X"
      pbSEPlay("GUI sel buzzer") # Sonido de error opcional
    end
  end

  def cerrar_menu
    pbFadeOutAndHide(@sprites)
    @menu_terminated = true
  end

  def dispose_sprites
    @sprites.values.each { |sprite| sprite.dispose }
  end
end