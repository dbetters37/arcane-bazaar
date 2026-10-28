package com.spiritarena.data

enum class EnergyType { FIRE, WATER, EARTH, SHADOW, LIGHT, RANDOM }
enum class Role { UTILITY, SUPPORT, CONTROL, ASSASSIN, BRUISER, TANK, DAMAGE, STRATEGIST, FINISHER, DUELIST, PROTECTION, SCALING }
enum class TargetType { ENEMY, ALLY, SELF, ALL_ENEMIES, ALL_ALLIES, NONE }

data class EnergyPool(val values: Map<EnergyType, Int> = EnergyType.entries.associateWith { 0 }) {
    operator fun get(t: EnergyType)=values[t]?:0
    fun add(t:EnergyType,n:Int=1)=copy(values=values+(t to (get(t)+n)))
    fun total()=values.values.sum()
}
data class AbilityCost(val required: Map<EnergyType,Int> = emptyMap())
data class AbilityDefinition(val id:String,val name:String,val description:String,val cost:AbilityCost=AbilityCost(),val cooldown:Int=0,val target:TargetType=TargetType.ENEMY,val undetectable:Boolean=false)
data class SpiritDefinition(val id:String,val name:String,val element:EnergyType,val role:Role,val shortDescription:String,val maxHealth:Int=100,val passiveName:String,val passiveDescription:String,val abilities:List<AbilityDefinition>)
data class StatusEffect(val id:String,val name:String,val remainingTurns:Int?=null,val stacks:Int=1,val hidden:Boolean=false,val amount:Int=0,val sourceId:String="",val sourceTeamIndex:Int?=null,val tickTeamIndex:Int?=null,val selectedAbilityId:String?=null,val targetSpiritIndex:Int?=null)
data class SpiritState(val definition:SpiritDefinition,val health:Int=definition.maxHealth,val shield:Int=0,val cooldowns:Map<String,Int> = emptyMap(),val statuses:List<StatusEffect> = emptyList(),val alive:Boolean=true,val lastAbilityId:String?=null,val lastHarmfulTarget:Int?=null,val corpseConsumed:Boolean=false,val summonOwner:Int?=null,val lastActionTurn:Int=-99,val lastActionHarmful:Boolean=false,val damagedTurn:Int=-99,val triggers:Map<String,Int> = emptyMap())
data class TeamState(val spirits:List<SpiritState>,val energy:EnergyPool=EnergyPool()) { val livingCount get()=spirits.count{it.alive && it.summonOwner==null} }
data class BattleState(val teams:List<TeamState>,val activeTeamIndex:Int,val round:Int=1,val firstPlayerIndex:Int,val winnerTeamIndex:Int?=null,val log:List<String> = emptyList(), val lastRoll:List<EnergyType> = emptyList(), val rollId:Int = 0,val turnSerial:Int=0)

// Ownership belongs to the caster, never the host of a trap. Unknown owners stay private.
fun StatusEffect.isVisibleTo(viewerTeamIndex: Int, foresight: Boolean = false): Boolean =
    foresight || !hidden || (sourceId.isNotBlank() && sourceTeamIndex == viewerTeamIndex)
