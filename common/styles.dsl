// Shared styles. Included INSIDE the `views { }` block of every stage workspace.

styles {
    element "Person" {
        shape Person
        background #08427b
        color #ffffff
    }
    element "Software System" {
        background #1168bd
        color #ffffff
    }
    element "External" {
        background #8a8a8a
        color #ffffff
    }
    element "Container" {
        background #438dd5
        color #ffffff
    }
    element "Database" {
        shape Cylinder
    }
    element "Queue" {
        shape Pipe
        background #7a5ea8
    }
    element "Integration" {
        background #d9822b
    }
    element "Desktop" {
        shape RoundedBox
    }
    relationship "Relationship" {
        thickness 2
        routing Orthogonal
    }
}
