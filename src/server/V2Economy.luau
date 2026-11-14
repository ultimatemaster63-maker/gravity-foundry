--!strict
-- Server-owned V2 economy rules. Field ammunition is deliberately separate.
local Economy = {}
Economy.inductionCost = 180
export type Ledger = {
	salvage: number,
	ferrite: number,
	claimed: { [string]: boolean },
	induction: boolean,
	inductionKit: boolean,
}
function Economy.new(): Ledger
	return { salvage = 0, ferrite = 0, claimed = {}, induction = false, inductionKit = false }
end
function Economy.claim(
	ledger: Ledger,
	generation: string,
	resource: string,
	amount: number
): boolean
	if
		generation == ""
		or ledger.claimed[generation]
		or amount <= 0
		or amount ~= math.floor(amount)
	then
		return false
	end
	if resource ~= "salvage" and resource ~= "ferrite" then
		return false
	end
	ledger.claimed[generation] = true
	if resource == "salvage" then
		ledger.salvage += amount
	else
		ledger.ferrite += amount
	end
	return true
end
function Economy.forgeInduction(ledger: Ledger): boolean
	if ledger.induction or ledger.salvage < Economy.inductionCost or not ledger.inductionKit then
		return false
	end
	ledger.salvage -= Economy.inductionCost
	ledger.induction = true
	return true
end
return Economy
