mock_provider "mongodbatlas" {}

variables {
  name   = "test-project"
  org_id = "000000000000000000000000"
}

run "minimal_project" {
  command = plan
  assert {
    condition     = mongodbatlas_project.this[0].name == var.name
    error_message = "Expected project name to match input"
  }
}

run "complete_project" {
  command = plan
  variables {
    project_settings = {
      is_data_explorer_enabled          = false
      is_extended_storage_sizes_enabled = true
    }
    limits = {
      "atlas.project.deployment.clusters" = 10
    }
    maintenance_window = {
      enabled     = true
      day_of_week = 7
      hour_of_day = 2
    }
    ip_access_list = [
      { source = "203.0.113.0/24", comment = "Office VPN" },
    ]
    log_integration = {
      otel = [
        {
          log_types = ["MONGOD", "MONGOD_AUDIT"]
          endpoint  = "https://otel.example.com:4318"
          headers   = [{ name = "Authorization", value = "Bearer token" }]
        }
      ]
    }
    backup_compliance_policy = {
      authorized_email           = "security@example.com"
      authorized_user_first_name = "Jane"
      authorized_user_last_name  = "Doe"
    }
    tags = {
      Environment = "production"
    }
  }
  assert {
    condition     = length(mongodbatlas_project.this) == 1
    error_message = "Expected project resource to be created"
  }
  assert {
    condition     = length(module.maintenance_window) == 1
    error_message = "Expected maintenance_window submodule to be instantiated"
  }
  assert {
    condition     = length(module.ip_access_list) == 1
    error_message = "Expected ip_access_list submodule to be instantiated"
  }
  assert {
    condition     = length(module.log_integration) == 1
    error_message = "Expected log_integration submodule to be instantiated"
  }
  assert {
    condition     = length(module.backup_compliance_policy) == 1
    error_message = "Expected backup_compliance_policy submodule to be instantiated"
  }
}


run "ip_access_list_entries" {
  command = plan
  variables {
    ip_access_list = [
      { source = "203.0.113.0/24", comment = "Office VPN" },
      { source = "198.51.100.10" },
      { source = "sg-0123456789abcdef0" },
      { source = "2001:0db8:0000:0000:0000:0000:0000:0001" }
    ]
  }
  assert {
    condition     = length(module.ip_access_list) == 1
    error_message = "Expected ip_access_list submodule to be instantiated"
  }
  assert {
    condition     = length(module.ip_access_list[0].entries) == 4
    error_message = "Expected four IP access list resources"
  }
}

run "maintenance_window_configured" {
  command = plan
  variables {
    maintenance_window = {
      enabled     = true
      day_of_week = 7
      hour_of_day = 3
      auto_defer  = false
    }
  }
  assert {
    condition     = length(module.maintenance_window) == 1
    error_message = "Expected maintenance_window submodule to be instantiated"
  }
}

run "maintenance_window_disabled_default" {
  command = plan
  variables {
    maintenance_window = {
      enabled = false
    }
  }
  assert {
    condition     = length(module.maintenance_window) == 0
    error_message = "Expected maintenance_window submodule to be disabled when enabled is false"
  }
}

run "maintenance_window_enabled_requires_day_and_hour" {
  command = plan
  variables {
    maintenance_window = {
      enabled     = true
      day_of_week = null
      hour_of_day = null
    }
  }
  expect_failures = [var.maintenance_window]
}

run "default_feature_set_invalid_value" {
  command = plan
  variables {
    default_feature_set = "INVALID"
  }
  expect_failures = [var.default_feature_set]
}

# AI settings attributes are Optional+Computed in the provider schema, so their values are only
# known after apply. We only verify the plan succeeds and the project resource is created.
run "default_feature_set_standard" {
  command = plan
  variables {
    default_feature_set = "STANDARD"
  }
  assert {
    condition     = length(mongodbatlas_project.this) == 1
    error_message = "Expected project to be created"
  }
}

run "default_feature_set_recommended" {
  command = plan
  variables {
    default_feature_set = "RECOMMENDED"
  }
  assert {
    condition     = length(mongodbatlas_project.this) == 1
    error_message = "Expected project to be created"
  }
  assert {
    condition     = mongodbatlas_project.this[0].is_cluster_ai_assistant_enabled == true
    error_message = "Expected is_cluster_ai_assistant_enabled to be true in RECOMMENDED mode"
  }
  assert {
    condition     = mongodbatlas_project.this[0].is_data_explorer_gen_ai_features_enabled == true
    error_message = "Expected is_data_explorer_gen_ai_features_enabled to be true in RECOMMENDED mode"
  }
  assert {
    condition     = mongodbatlas_project.this[0].is_data_explorer_gen_ai_sample_document_passing_enabled == true
    error_message = "Expected is_data_explorer_gen_ai_sample_document_passing_enabled to be true in RECOMMENDED mode"
  }
  assert {
    condition     = mongodbatlas_project.this[0].is_native_reranking_enabled == true
    error_message = "Expected is_native_reranking_enabled to be true in RECOMMENDED mode"
  }
}

# Checks that an explicit value reaches the resource. This run cannot check the unset case: the
# attribute is Optional+Computed in the provider schema, so an unset value is unknown at plan.
# A module default would instead show up in the plan snapshots of the examples that leave it unset.
run "atlas_home_page_ai_assistant_passthrough" {
  command = plan
  variables {
    project_settings = {
      is_atlas_home_page_ai_assistant_enabled = false
    }
  }
  assert {
    condition     = mongodbatlas_project.this[0].is_atlas_home_page_ai_assistant_enabled == false
    error_message = "Expected is_atlas_home_page_ai_assistant_enabled to match project_settings"
  }
}
