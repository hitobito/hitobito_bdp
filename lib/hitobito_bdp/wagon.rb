# frozen_string_literal: true

#  Copyright (c) 2012-2026, Bund der Pfadfinder*innen e.V.. This file is part of
#  hitobito_bdp and licensed under the Affero General Public License version 3
#  or later. See the COPYING file at the top-level directory or at
#  https://github.com/hitobito/hitobito_bdp.

module HitobitoBdp
  class Wagon < Rails::Engine
    include Wagons::Wagon

    # Set the required application version.
    app_requirement ">= 0"

    # Add a load path for this specific wagon
    config.autoload_paths += %W[
      #{config.root}/app/abilities
      #{config.root}/app/domain
      #{config.root}/app/jobs
    ]

    config.to_prepare do # rubocop:disable Metrics/BlockLength
      # extend application classes here
      RoleAbility.prepend Bdp::RoleAbility
      GroupAbility.prepend Bdp::GroupAbility
      Person.prepend Bdp::Person
      Export::Pdf::Document.prepend Bdp::Export::Pdf::Document
      Export::Pdf::EfzAntrag.prepend Bdp::Export::Pdf::EfzAntrag
      Group::PeopleManagers.prepend Bdp::Group::PeopleManagers
      GroupDecorator.prepend Bdp::GroupDecorator
      GroupResource.prepend Bdp::GroupResource
      GroupsController.prepend Bdp::GroupsController

      Groups::SelfRegistrationController.prepend Bdp::Groups::SelfRegistrationController
      Groups::SelfInscriptionController.prepend Bdp::Groups::SelfInscriptionController
      FilterNavigation::People.prepend Bdp::FilterNavigation::People
      PeopleController.include Bdp::PeopleController

      Group::Gruppen.children Group::StammGruppeGilde, Group::StammGruppeErwachsenenkreis

      {Group::Bundesebene => Group::BundKursteams,
       Group::Landesverband => Group::LandKursteams,
       Group::Bezirk => Group::BezirkKursteams}.each do |layer_group, kursteams_type|
        layer_group.children kursteams_type
        layer_group.default_children += [kursteams_type]
      end

      Group::Stamm.used_attributes += [:efz_in_aufnahmeantrag]

      [Group::Bundesebene, Group::Landesverband, Group::Bezirk, Group::Stamm].each do |layer_group|
        layer_group.used_attributes += [:rechtsform]
      end

      Group::Landesverband.fee_kind_restrictable = true

      Role::Permissions << :create_membership_roles

      [Group::Bundesebene::MVAdmin,
        Group::Bundesgeschaeftsstelle::Bundesgeschaeftsfuehrung,
        Group::Bundesgeschaeftsstelle::MitgliederverwaltungBund].each do |role|
        role.permissions += [:create_membership_roles]
      end
    end

    initializer "bdp.add_settings" do |_app|
      Settings.add_source!(File.join(paths["config"].existent, "settings.yml"))
      Settings.reload!
    end

    initializer "bdp.add_inflections" do |_app|
      ActiveSupport::Inflector.inflections do |inflect|
        # inflect.irregular "census", "censuses"
      end
    end

    private

    def seed_fixtures
      fixtures = root.join("db", "seeds")
      ENV["NO_ENV"] ? [fixtures] : [fixtures, File.join(fixtures, Rails.env)] # rubocop:disable Rails/EnvironmentVariableAccess -- This is initialization
    end
  end
end
