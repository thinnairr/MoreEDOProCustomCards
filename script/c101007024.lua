--Mirage Millennium-Eyes Restrict
local s,id=GetID()
local MILLENNIUM_EYES_ILLUSIONIST=89785779
s.listed_names={MILLENNIUM_EYES_ILLUSIONIST}
function s.initial_effect(c)
	c:EnableReviveLimit()
	Fusion.AddProcMix(c,true,true,s.matfilter1,s.matfilter2)
	--ATK/DEF gain from monsters equipped by this card's effect
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(s.defval)
	c:RegisterEffect(e2)
	--Neither monster is destroyed by battle
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_INDESTRUCTIBLE_BATTLE)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetCode(EFFECT_INDESTRUCTIBLE_BATTLE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e4:SetTarget(s.indtg)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	--Reselect the attack target
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCondition(s.atkcon)
	e5:SetTarget(s.atktg)
	e5:SetOperation(s.atkop)
	c:RegisterEffect(e5)
	--Equip the surviving monster
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_EQUIP)
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCode(EVENT_DAMAGE_STEP_END)
	e6:SetCondition(s.eqcon)
	e6:SetTarget(s.eqtg)
	e6:SetOperation(s.eqop)
	c:RegisterEffect(e6)
end
function s.matfilter1(c,fc,sumtype,tp)
	return c:IsSummonCode(fc,sumtype,tp,MILLENNIUM_EYES_ILLUSIONIST) or c:IsRace(RACE_ILLUSION,fc,sumtype,tp)
end
function s.matfilter2(c,fc,sumtype,tp)
	return c:IsRace(RACE_FIEND|RACE_SPELLCASTER,fc,sumtype,tp)
end
--① ATK/DEF
function s.eqfilter(c)
	return c:GetFlagEffect(id)>0
end
function s.atkval(e,c)
	local g=c:GetEquipGroup():Filter(s.eqfilter,nil)
	local sum=0
	for tc in g:Iter() do
		if tc:GetTextAttack()>0 then sum=sum+tc:GetTextAttack() end
	end
	return sum
end
function s.defval(e,c)
	local g=c:GetEquipGroup():Filter(s.eqfilter,nil)
	local sum=0
	for tc in g:Iter() do
		if tc:GetTextDefense()>0 then sum=sum+tc:GetTextDefense() end
	end
	return sum
end
--② battle indestructibility for the opponent's monster
function s.indtg(e,c)
	return c==e:GetHandler():GetBattleTarget()
end
--③ reselect the attack target
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetAttacker():IsControler(1-tp)
end
function s.rtfilter(c,at)
	return c~=at
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.GetMatchingGroupCount(s.rtfilter,tp,LOCATION_MZONE,0,Duel.GetAttackTarget())>0
	end
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.rtfilter,tp,LOCATION_MZONE,0,Duel.GetAttackTarget())
	if #g==0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACKTARGET)
	local tc=g:Select(tp,1,1,nil):GetFirst()
	if tc then Duel.ChangeAttackTarget(tc) end
end
--④ equip the surviving monster
function s.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetHandler():GetBattleTarget()
	return bc and bc:IsControler(1-tp) and bc:IsLocation(LOCATION_MZONE)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,0,0)
end
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if not (c:IsRelateToEffect(e) and c:IsFaceup() and bc and bc:IsRelateToBattle()) then return end
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if not Duel.Equip(tp,bc,c,false) then return end
	bc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetValue(function(e,ec) return e:GetLabelObject()==ec end)
	e1:SetLabelObject(c)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	bc:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CHANGE_TYPE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(TYPE_SPELL+TYPE_EQUIP)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
	bc:RegisterEffect(e2)
end