# frozen_string_literal: true

#  Copyright (c) 2026, Bund der Pfadfinderinnen und Pfadfinder e.V.. This file is part of
#  hitobito_bdp and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_bdp.

require "spec_helper"

describe "Group::StammGruppeErwachsenenkreis" do
  it "may be created below Gruppen" do
    expect(Group::Gruppen.possible_children).to include(Group::StammGruppeErwachsenenkreis)
  end

  it "has the roles Sprecher*in and Erwachsene*r" do
    expect(Group::StammGruppeErwachsenenkreis.role_types.map(&:label))
      .to eq(["Erwachsenenkreis-Sprecher*in", "Erwachsene*r"])
  end
end
