# 用桩对象测试修改后的牵绊变身逻辑（不依赖游戏引擎）
module PBEffects
  Transform = 0
end

module Battle
  module AbilityEffects
    class HH
      attr_reader :list
      def initialize; @list = {}; end
      def add(ability, prc); @list[ability] = prc; end
      def trigger(ability, *args)
        prc = @list[ability]
        return nil if !prc
        prc.call(ability, *args)
      end
    end
    OnSwitchIn = HH.new
    OnEndOfUsingMove = HH.new
  end
end

def _INTL(str, *args)
  s = str.dup
  args.each_with_index { |a, i| s.gsub!("{#{i + 1}}", a.to_s) }
  s
end

src = File.read(File.join(__dir__, "..", "scripts_src", "0229_Battle_AbilityEffects.rb")).gsub("\r\n", "\n")
start = src.index("#===============================================================================\n# Battle Bond")
stop  = src.index("Battle::AbilityEffects::OnEndOfUsingMove.add(:BEASTBOOST")
raise "markers not found" if !start || !stop
eval(src[start...stop])

DamageState = Struct.new(:fainted)

class MockBattler
  attr_accessor :form, :index, :pokemonIndex
  attr_reader :raises, :species
  def initialize(index: 0, pokemonIndex: 0, form: 1, species: :GRENINJA)
    @index = index; @pokemonIndex = pokemonIndex; @form = form
    @species = species; @raises = []; @stages = {}
  end
  def fainted?; false; end
  def effects; @effects ||= Hash.new; end
  def isSpecies?(s); @species == s; end
  def idxOpposingSide; (@index & 1) ^ 1; end
  def pbThis; "Greninja"; end
  def stage(stat); @stages[stat].to_i; end
  def damageState; @damageState ||= DamageState.new(false); end
  def pbCanRaiseStatStage?(stat, user); stage(stat) < 6; end
  def pbRaiseStatStage(stat, inc, user, showAnim = true)
    return false if stage(stat) >= 6
    @stages[stat] = stage(stat) + inc
    @raises << [stat, inc]
    true
  end
  def pbChangeForm(newform, msg)
    @form = newform
    @raises << [:form, newform]
    @battle.pbDisplay(msg) if msg
  end
  attr_writer :battle
end

class MockBattle
  attr_reader :battleBond, :log
  def initialize
    @battleBond = [Array.new(6, false), Array.new(6, false)]
    @log = []
  end
  def pbShowAbilitySplash(b); @log << [:splash_on]; end
  def pbHideAbilitySplash(b); @log << [:splash_off]; end
  def pbDisplay(msg); @log << [:msg, msg]; end
  def pbAllFainted?(side); false; end
  def log_has?(text); @log.any? { |e| e[0] == :msg && e[1].include?(text) }; end
end

$fail = 0
def check(name, cond, extra = nil)
  if cond
    puts "  PASS  #{name}"
  else
    $fail += 1
    puts "  FAIL  #{name}#{extra ? "  (#{extra})" : ''}"
  end
end

puts "1) 出场触发：变身 + 攻/特攻/速各 +1"
b = MockBattler.new(form: 1); bt = MockBattle.new; b.battle = bt
Battle::AbilityEffects::OnSwitchIn.trigger(:BATTLEBOND, b, bt, true)
check("form -> 2", b.form == 2, "form=#{b.form}")
check("三处能力提升", b.raises.count { |r| r[0].is_a?(Symbol) && r[0] != :form } == 3, b.raises.inspect)
check("ATTACK/SPECIAL_ATTACK/SPEED 各 1", BATTLE_TEST_STATS = nil) if false
check("stat stages = 1", [:ATTACK, :SPECIAL_ATTACK, :SPEED].all? { |s| b.stage(s) == 1 })
check("battleBond 标记已置位", bt.battleBond[0][0] == true)
check("有变身台词", bt.log_has?("Greninja Ash"), bt.log.map(&:to_s).join(" | "))

puts "2) 同一场战斗再次上场：不会重复变身/提升"
before = b.raises.size
Battle::AbilityEffects::OnSwitchIn.trigger(:BATTLEBOND, b, bt, true)
check("没有新增提升", b.raises.size == before, b.raises.inspect)

puts "3) switch_in=false（如特性被重新触发）不生效"
b2 = MockBattler.new(form: 1); bt2 = MockBattle.new; b2.battle = bt2
Battle::AbilityEffects::OnSwitchIn.trigger(:BATTLEBOND, b2, bt2, false)
check("未变身", b2.form == 1, "form=#{b2.form}")
check("无提升", b2.raises.empty?)

puts "4) 击杀后：能力再各 +1（可叠加）"
target = MockBattler.new(index: 1, species: :PIKACHU)
target.damageState.fainted = true
Battle::AbilityEffects::OnEndOfUsingMove.trigger(:BATTLEBOND, b, [target], nil, bt)
check("总提升次数 6（出场 3 + 击杀 3）", b.raises.count { |r| r[0].is_a?(Symbol) && r[0] != :form } == 6, b.raises.inspect)
check("stat stages = 2", [:ATTACK, :SPECIAL_ATTACK, :SPEED].all? { |s| b.stage(s) == 2 })
check("击杀没有再触发变身", b.form == 2)

puts "5) 第二次击杀：继续叠加到 3"
Battle::AbilityEffects::OnEndOfUsingMove.trigger(:BATTLEBOND, b, [target], nil, bt)
check("stat stages = 3", [:ATTACK, :SPECIAL_ATTACK, :SPEED].all? { |s| b.stage(s) == 3 })

puts "6) 未出场过的忍蛙直接击杀也能变身 + 提升"
b3 = MockBattler.new(form: 1); bt3 = MockBattle.new; b3.battle = bt3
Battle::AbilityEffects::OnEndOfUsingMove.trigger(:BATTLEBOND, b3, [target], nil, bt3)
check("form -> 2", b3.form == 2)
check("提升 3 次", b3.raises.count { |r| r[0].is_a?(Symbol) && r[0] != :form } == 3)
check("标记已置位", bt3.battleBond[0][0] == true)

puts "7) 能力已满时出场：不报错，提示已达上限"
b4 = MockBattler.new(form: 1); bt4 = MockBattle.new; b4.battle = bt4
3.times { [:ATTACK, :SPECIAL_ATTACK, :SPEED].each { |s| b4.pbRaiseStatStage(s, 2, b4) } }
b4.raises.clear
Battle::AbilityEffects::OnSwitchIn.trigger(:BATTLEBOND, b4, bt4, true)
check("没有提升", b4.raises.reject { |r| r[0] == :form }.empty?, b4.raises.inspect)
check("有上限提示", bt4.log_has?("no pueden subir más"))

puts "8) 非甲贺忍蛙不触发"
b5 = MockBattler.new(form: 0, species: :PIKACHU); bt5 = MockBattle.new; b5.battle = bt5
Battle::AbilityEffects::OnSwitchIn.trigger(:BATTLEBOND, b5, bt5, true)
check("无动作", b5.raises.empty? && b5.form == 0)

puts
puts $fail.zero? ? "ALL TESTS PASSED" : "#{$fail} TEST(S) FAILED"
exit($fail.zero? ? 0 : 1)
