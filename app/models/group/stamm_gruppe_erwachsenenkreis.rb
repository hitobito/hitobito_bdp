# frozen_string_literal: true

#  Copyright (c) 2026, Bund der Pfadfinderinnen und Pfadfinder e.V.. This file is part of
#  hitobito_bdp and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_bdp.

class Group::StammGruppeErwachsenenkreis < ::Group
  ### ROLES

  class Sprecher < ::Role
    self.permissions = [:group_read]
    self.sgbviii_required = true
  end

  class Erwachsener < ::Role
    self.permissions = []
  end

  roles Sprecher, Erwachsener
end
