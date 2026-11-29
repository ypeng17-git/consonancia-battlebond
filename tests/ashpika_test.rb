# 避雷针+（ASHPIKA）处理器测试：用桩对象验证 0229 里追加的逻辑
module PBEffects; end

module Battle
  module AbilityEffects
    class HH
      attr_reader :list
      def initialize; @list = {}; end
      def add(ability, prc); @list[ability] = prc; end
      def call(ability, *args); @list[ability].call(ability, *args); end
    end
    MoveImmunity = HH.new
    DamageCalcFromUser = HH.new
  end
end

def _INTL(s, *a); s; end

src = File.read(File.join(__dir__, "..", "scripts_src", "0229_Battle_AbilityEffects.rb")).gsub("\r\n", "\n")
start = src.index("# 【和音修改】避雷针+（ASHPIKA）")
raise "block not found" if !start
eval(src[start..])

$fail = 0
def check(name, cond, extra = nil)
  puts((cond ? "  PASS  " : "  FAIL  ") + name + (cond || !extra ? "" : "  (#{extra})"))
  $fail += 1 if !cond
end

class MockTarget
  attr_reader :calls
  def initialize(electric_ok: true)
    @calls = []
    @electric_ok = electric_ok
  end
  def pbMoveImmunityStatRaisingAbility(user, move, type, immune_type, stat, inc, show_message)
    @calls << [type, immune_type, stat, inc, show_message]
    return type == immune_type
  end
end

class MockUser
  attr_accessor :species, :item
  def initialize(species: :PIKACHU, item: nil)
    @species = species; @item = item
  end
  def isSpecies?(s); @species == s; end
  def hasActiveItem?(i); @item == i; end
end

puts "1) 电属性招式被吸引并提升特攻 1 级"
t = MockTarget.new
ret = Battle::AbilityEffects::MoveImmunity.call(:ASHPIKA, nil, t, nil, :ELECTRIC, nil, true)
check("返回 true（免疫生效）", ret == true)
check("以 ELECTRIC / SPECIAL_ATTACK / +1 调用", t.calls == [[:ELECTRIC, :ELECTRIC, :SPECIAL_ATTACK, 1, true]], t.calls.inspect)

puts "2) 非电属性招式不触发"
t2 = MockTarget.new
ret2 = Battle::AbilityEffects::MoveImmunity.call(:ASHPIKA, nil, t2, nil, :FIRE, nil, true)
check("返回 false", ret2 == false)

puts "3) 自带电气球：皮卡丘未携带电气球时双攻 ×2"
mults = { attack_multiplier: 1.0 }
Battle::AbilityEffects::DamageCalcFromUser.call(:ASHPIKA, MockUser.new, nil, nil, mults, 0, :ELECTRIC)
check("attack_multiplier = 2.0", (mults[:attack_multiplier] - 2.0).abs < 1e-9, mults.inspect)

puts "4) 真正携带电气球时不叠加"
mults2 = { attack_multiplier: 1.0 }
Battle::AbilityEffects::DamageCalcFromUser.call(:ASHPIKA, MockUser.new(item: :LIGHTBALL), nil, nil, mults2, 0, :ELECTRIC)
check("attack_multiplier 保持 1.0", (mults2[:attack_multiplier] - 1.0).abs < 1e-9, mults2.inspect)

puts "5) 非皮卡丘不享受加成"
mults3 = { attack_multiplier: 1.0 }
Battle::AbilityEffects::DamageCalcFromUser.call(:ASHPIKA, MockUser.new(species: :RAICHU), nil, nil, mults3, 0, :ELECTRIC)
check("attack_multiplier 保持 1.0", (mults3[:attack_multiplier] - 1.0).abs < 1e-9)

puts "6) 静态检查：三处补丁都在"
def contains?(file, needle)
  File.read(File.join(__dir__, "..", "scripts_src", file)).include?(needle)
end
check("0173 属性免疫穿透", contains?("0173_Move_UsageCalculations.rb", "user.hasActiveAbility?(:ASHPIKA)"))
check("0172 特性免疫穿透", contains?("0172_Move_Usage.rb", "user.hasActiveAbility?(:ASHPIKA) && self.damagingMove?"))
check("0166 电招吸引", contains?("0166_Battler_UseMoveTargeting.rb", "pbChangeTargetByAbility(:ASHPIKA, :ELECTRIC"))
battler_src = File.read(File.join(__dir__, "..", "scripts_src", "0159_Battle_Battler.rb"))
check("0159 不可被交换/无效化（unstoppable）", battler_src.scan(/:ASHPIKA/).size >= 2)

puts "7) 属性免疫穿透：电打地面从 0 倍变 1 倍"
module PBEffects
  Foresight = 0
  MiracleEye = 1
end
module Effectiveness
  INEFFECTIVE = 0
  NORMAL_EFFECTIVE_MULTIPLIER = 1
  SUPER_EFFECTIVE_MULTIPLIER = 2
  NOT_VERY_EFFECTIVE_MULTIPLIER = 0.5
  def self.calculate(mt, dt); (mt == :ELECTRIC && dt == :GROUND) ? 0 : 1; end
  def self.ineffective_type?(mt, dt); mt == :ELECTRIC && dt == :GROUND; end
  def self.super_effective_type?(mt, dt); false; end
end
class TypeModStub
  SRC = File.read(File.join(__dir__, "..", "scripts_src", "0173_Move_UsageCalculations.rb")).gsub("\r\n", "\n")
  body = SRC[SRC.index("  def pbCalcTypeModSingle")...SRC.index("  def pbCalcTypeMod(moveType, user, target)")]
  class_eval(body)
end
class TStub
  def effects; {}; end
  def hasActiveItem?(i); false; end
  def effectiveWeather; :None; end
  def airborne?; false; end
  def pbHasType?(t); false; end
end
class UStub
  def initialize(a); @a = a; end
  def hasActiveAbility?(a); @a; end
end
tm = TypeModStub.new
check("有避雷针+ 时 = 1 倍", tm.pbCalcTypeModSingle(:ELECTRIC, :GROUND, UStub.new(true), TStub.new) == 1)
check("没有避雷针+ 时仍是 0 倍", tm.pbCalcTypeModSingle(:ELECTRIC, :GROUND, UStub.new(false), TStub.new) == 0)

puts
puts($fail.zero? ? "ALL TESTS PASSED" : "#{$fail} TEST(S) FAILED")
exit($fail.zero? ? 0 : 1)
