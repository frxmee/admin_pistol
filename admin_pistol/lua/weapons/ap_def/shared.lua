DEFINE_BASECLASS("weapon_base")

if SERVER then
    AddCSLuaFile()
end

SWEP.PrintName = "Admin Pistol"
SWEP.Author = "Fr1mee"
SWEP.Instructions = " "
SWEP.Category = "Fr1mee"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/v_pistol.mdl" 
SWEP.WorldModel = "models/weapons/w_pistol.mdl"

SWEP.Primary.Recoil = 0
SWEP.Primary.Damage = 999999
SWEP.Primary.Spread = 0
SWEP.Primary.NumberofShots = 1
SWEP.Primary.Delay = 0.05
SWEP.Primary.Ammo = "none"
SWEP.Primary.Automatic = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1

SWEP.Primary.Sound = Sound("Weapon_357.Single")

if CLIENT then
    SWEP.WepSelectIcon = surface.GetTextureID("materials/entities/admin_pistol")
end

function SWEP:CreateExplosion(pos)
     if SERVER then
        local explosion = ents.Create("env_explosion")
        if IsValid(explosion) then
            explosion:SetPos(pos)
            explosion:Spawn()
            explosion:SetKeyValue("iMagnitude", "400")
            explosion:SetOwner(self.Owner)
            explosion:Fire("Explode", 0, 0)
            explosion:EmitSound("ambient/explosions/explode_4.wav")
        end
    end
end

function SWEP:CanPrimaryAttack()
    return true
end

function SWEP:PrimaryAttack()
    if not self:CanPrimaryAttack() then return end

    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

    local owner = self.Owner
    
    local bullet = {}
    bullet.Num = self.Primary.NumberofShots
    bullet.Src = owner:GetShootPos()
    bullet.Dir = owner:GetAimVector()
    bullet.Spread = Vector(self.Primary.Spread, self.Primary.Spread, 0)
    bullet.Tracer = 1
    bullet.TracerName = ""
    bullet.Force = 10
    bullet.Damage = self.Primary.Damage
    bullet.Callback = function(attacker, tr, dmginfo)
        if tr.Entity == owner then
            dmginfo:SetDamage(0)
            return
        end
        dmginfo:SetDamage(self.Primary.Damage)
    end

    owner:FireBullets(bullet)
    self:EmitSound(self.Primary.Sound, 70, 90)
    self.NextSound = CurTime() + 0.5

    if CLIENT then
        local ang = self.Owner:EyeAngles()
        ang.pitch = ang.pitch - self.Primary.Recoil
        self.Owner:SetEyeAngles(ang)
    end
end

function SWEP:SecondaryAttack()
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    
    local tr = self.Owner:GetEyeTrace()
    if tr.Hit then
        self:CreateExplosion(tr.HitPos)
    end
end

function SWEP:Think()
    if self.Owner:KeyDown(IN_ATTACK) then
        self:PrimaryAttack()
    end
    if self.Owner:KeyDown(IN_ATTACK2) then
        self:SecondaryAttack()
    end
end

function SWEP:Holster()
    return true
end

function SWEP:Deploy()
    return true
end

hook.Add("EntityTakeDamage", "AdminPistolNoSelfExplosion", function(target, dmginfo)
    if target == dmginfo:GetAttacker() and dmginfo:GetInflictor():GetClass() == "env_explosion" then
        dmginfo:SetDamage(0)
        return true
    end
end)
