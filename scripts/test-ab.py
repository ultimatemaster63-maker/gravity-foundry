"""Exercise A/B server and targeting logic with the existing mock. No engine or inputs."""
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1]
program = (root/'tests/server_mock.luau').read_text() + """
game.ReplicatedStorage=storage
Vector3.yAxis=vec(0,1,0)
cmeta.__index.Rotation=cf()
player.Character.Humanoid.Died.Once=player.Character.Humanoid.Died.Connect
local oldType=typeof
local function typeof(x) return if getmetatable(x)==imeta then "Instance" else oldType(x) end
function methods:ClearAllChildren()
 for _,child in table.clone(self:GetChildren()) do child:Destroy() end
end
function methods:GetAttributes() return table.clone(self._attributes) end
function methods:Clone()
 local p=Instance.new(self.ClassName)
 p._props=table.clone(self._props)
 p._props.Parent=nil
 p._attributes=table.clone(self._attributes)
 return p
end
local pending={}
function task.delay(dt,f) table.insert(pending,{now+dt,f}) end
local function advance(dt)
 now+=dt
 for i=#pending,1,-1 do
  if pending[i][1]<=now then table.remove(pending,i)[2]() end
 end
 RunService.Heartbeat:Fire(dt)
end
function workspace:Raycast()
 if blocked then return {Instance=Instance.new("Part")} end
 if hitTarget then return {Instance=hitTarget,Position=hitTarget.Position} end
end
local modules={Gear={}}
local script={Parent={}}
local function require(m) return assert(modules[m.Name]) end
"""
for name in ['MagneticProfiles','Motion','MetalBody','Targeting','Field','Cycle','Bay']:
    path = 'ab' if name in ('Field','Cycle','Bay') else 'v2/shared'
    program += f'\nscript.Parent.{name}={{Name="{name}"}}\nshared.{name}=script.Parent.{name}\n'
    program += f'modules.{name}=(function()\n'+(root/f'src/{path}/{name}.luau').read_text()+'\nend)()\n'
program += 'shared.Gear={Name="Gear"}\n' + (root/'src/ab/Main.server.luau').read_text()
program += """
local function send(verb,target) action.OnServerEvent:Fire(player,generation,verb,target) end
local function billet()
 for _,p in world:GetChildren() do
  if p.Name=="Steel billet" and not p:GetAttribute("Depleted") then return p end
 end
end
local function load()
 local n=#held
 send("pull",assert(billet()))
 advance(.9)
 assert(#held==n+1)
end
local function shoot(part)
 hitTarget=part
 send("launch",vec(0,4,-6))
 hitTarget=nil
 advance(1)
 assert(#held==0)
end
for i=1,10 do
 local old=bay.release
 local mode=if i%2==1 then "A" else "B"
 advance(.3)
 send(mode)
 assert(s.mode==mode and not s.won and not s.released and #held==0 and s.lift==0)
 send("pull",old)
 send("pull",bay.core)
 blocked=true
 send("pull",bay.release)
 blocked=false
 assert(#held==0 and not s.won and not s.released)
 load()
 load()
 send("pull",bay.release)
 advance(.9)
 assert(s.released and #held==2 and not bay.core:GetAttribute("ExtractionLocked"))
 if mode=="A" then assert(world["Jaw bridge"].Position.Y<1) else assert(world.Counterweight.Position.Y==5) end
 send("pull",bay.core)
 advance(.9)
 assert(s.won and #held==2)
end
print("PASS 10 alternating resets and full-rail recoveries, stale/locked/blocked pulls")
for i=1,10 do
 local previous=generation
 send("reset")
 assert(generation==previous+1 and s.mode=="B" and not s.won and s.lift==0)
 advance(.3)
end
print("PASS 10 consecutive reset commands")
send("A")
local r=player.Character.HumanoidRootPart
r.Position=vec(0,3,20)
send("pull",bay.release)
assert(not s.released)
r.Position=vec(0,3,7)
for i=1,8 do load() shoot(nil) assert(not s.released and s.lift==0) end
load()
shoot(bay.pad)
assert(s.lift==1)
advance(6)
assert(s.lift==0)
for _,mode in {"A","B"} do
 send(mode)
 load()
 shoot(bay.pad)
 send("pull",bay.core)
 advance(1)
 assert(s.won and not s.released)
end
print("PASS range rejection and both impact recoveries")
send("B")
for i=1,3 do load() shoot(bay.pad) assert(s.lift==i%2) end
send("pull",bay.core)
send("reset")
advance(1)
assert(not s.won and s.lift==0)
send("pull",bay.release)
player.Character.Humanoid:TakeDamage(100)
advance(4)
assert(not s.released and #held==0 and s.lift==0 and not s.won)
print("PASS 8 misses, supply renewal, A timeout, B reversal, reset mid-core and death mid-release")
"""
target=root/'.tools/ab-test.luau'
target.parent.mkdir(exist_ok=True)
target.write_text(program)
subprocess.run(['luau',target],check=True)
