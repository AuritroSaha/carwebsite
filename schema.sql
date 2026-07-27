-- CarScope database schema
-- Currently applied manually to a local PostgreSQL 18.4 instance
-- Database: car_info | Table: car_main_info
-- (naming reconciliation with model_feature_catalog from PROJECT_SPEC.md is an open question)

CREATE TYPE feature_status AS ENUM ('included', 'available', 'not included');

CREATE TABLE car_main_info (
    id                          SERIAL PRIMARY KEY,
    year                        SMALLINT        NOT NULL,
    make                        VARCHAR(50)     NOT NULL,
    model                       VARCHAR(100)    NOT NULL,
    trim                        VARCHAR(100)    NOT NULL,

    -- Safety & driver assist
    adaptive_cruise             feature_status  NOT NULL DEFAULT 'not included',
    adaptive_cruise_stop_and_go feature_status  NOT NULL DEFAULT 'not included',
    lane_centering              feature_status  NOT NULL DEFAULT 'not included',
    blind_spot_monitoring       feature_status  NOT NULL DEFAULT 'not included',
    rear_cross_traffic_alert    feature_status  NOT NULL DEFAULT 'not included',
    front_parking_sensors       feature_status  NOT NULL DEFAULT 'not included',
    rear_parking_sensors        feature_status  NOT NULL DEFAULT 'not included',
    surround_view_camera        feature_status  NOT NULL DEFAULT 'not included',

    -- Technology
    head_up_display             feature_status  NOT NULL DEFAULT 'not included',
    premium_audio               feature_status  NOT NULL DEFAULT 'not included',
    wireless_carplay            feature_status  NOT NULL DEFAULT 'not included',
    wired_carplay               feature_status  NOT NULL DEFAULT 'not included',
    android_auto                feature_status  NOT NULL DEFAULT 'not included',

    -- Comfort & convenience
    ventilated_front_seats      feature_status  NOT NULL DEFAULT 'not included',
    heated_front_seats          feature_status  NOT NULL DEFAULT 'not included',
    heated_rear_seats           feature_status  NOT NULL DEFAULT 'not included',
    memory_driver_seat          feature_status  NOT NULL DEFAULT 'not included',
    panoramic_roof              feature_status  NOT NULL DEFAULT 'not included',
    hands_free_liftgate         feature_status  NOT NULL DEFAULT 'not included',
    brake_hold                  feature_status  NOT NULL DEFAULT 'not included',

    UNIQUE (year, make, model, trim)
);

-- Example row (2021 Audi Q5 Prestige) inserted manually during prototyping:
--
-- INSERT INTO car_main_info (
--     year, make, model, trim,
--     adaptive_cruise, adaptive_cruise_stop_and_go, lane_centering,
--     blind_spot_monitoring, rear_cross_traffic_alert,
--     front_parking_sensors, rear_parking_sensors, surround_view_camera,
--     head_up_display, premium_audio,
--     wireless_carplay, wired_carplay, android_auto,
--     ventilated_front_seats, heated_front_seats, heated_rear_seats,
--     memory_driver_seat, panoramic_roof, hands_free_liftgate, brake_hold
-- )
-- VALUES (
--     2021, 'Audi', 'Q5', 'Prestige',
--     'included', 'included', 'included',
--     'included', 'included',
--     'included', 'included', 'included',
--     'included', 'included',
--     'not included', 'included', 'included',
--     'available', 'included', 'available',
--     'included', 'included', 'included', 'included'
-- );
