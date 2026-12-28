#pragma once

#include "core/tokenum.h"

#include <cstdint>

enum e_phrase_message : uint16_t {
    PHRASE_egyptian_city_attacked_title_P,                // =
    PHRASE_egyptian_city_attacked_title_C,                // =
    PHRASE_egyptian_city_attacked_initial_announcement_P, // =
    PHRASE_egyptian_city_attacked_initial_announcement_C, // =
    PHRASE_egyptian_city_attacked_first_reminder_P,       // =
    PHRASE_egyptian_city_attacked_first_reminder_C,       // =
    PHRASE_egyptian_city_attacked_last_reminder_P,        // =
    PHRASE_egyptian_city_attacked_last_reminder_C,        // =
    PHRASE_egyptian_city_attacked_comply_reason_P_A,      // =
                                                          ////    PHRASE_egyptian_city_attacked_comply_reason_P_B, // =
                                                          ////    PHRASE_egyptian_city_attacked_comply_reason_P_C, // =
    PHRASE_egyptian_city_attacked_comply_reason_C_A,      // =
                                                          //    PHRASE_egyptian_city_attacked_comply_reason_C_B, // =
                                                          //    PHRASE_egyptian_city_attacked_comply_reason_C_C, // =
    PHRASE_egyptian_city_attacked_too_late_reason_P_A,    // =
                                                          //    PHRASE_egyptian_city_attacked_too_late_reason_P_B, // =
                                                          //    PHRASE_egyptian_city_attacked_too_late_reason_P_C, // =
    PHRASE_egyptian_city_attacked_too_late_reason_C_A,    // =
                                                          //    PHRASE_egyptian_city_attacked_too_late_reason_C_B, // =
                                                          //    PHRASE_egyptian_city_attacked_too_late_reason_C_C, // =
    PHRASE_egyptian_city_attacked_refuse_reason_P_A,      // =
                                                          //    PHRASE_egyptian_city_attacked_refuse_reason_P_B, // =
                                                          //    PHRASE_egyptian_city_attacked_refuse_reason_P_C, // =
    PHRASE_egyptian_city_attacked_refuse_reason_C_A,      // =
                                                          //    PHRASE_egyptian_city_attacked_refuse_reason_C_B, // =
                                                          //    PHRASE_egyptian_city_attacked_refuse_reason_C_C, // =
    PHRASE_egyptian_city_attacked_lost_battle_reason_P_A, // =
    //    PHRASE_egyptian_city_attacked_lost_battle_reason_P_B, // =
    //    PHRASE_egyptian_city_attacked_lost_battle_reason_P_C, // =
    PHRASE_egyptian_city_attacked_lost_battle_reason_C_A, // =
    //    PHRASE_egyptian_city_attacked_lost_battle_reason_C_B, // =
    //    PHRASE_egyptian_city_attacked_lost_battle_reason_C_C, // =
    PHRASE_egyptian_city_attacked_no_reason_P_A, // =
                                                 //    PHRASE_egyptian_city_attacked_no_reason_P_B, // =
                                                 //    PHRASE_egyptian_city_attacked_no_reason_P_C, // =
    PHRASE_egyptian_city_attacked_no_reason_C_A, // =
                                                 //    PHRASE_egyptian_city_attacked_no_reason_C_B, // =
                                                 //    PHRASE_egyptian_city_attacked_no_reason_C_C, // =

    //*****Distant Battle**********************************
    PHRASE_distant_battle_title_P,                // =
    PHRASE_distant_battle_title_C,                // =
    PHRASE_distant_battle_initial_announcement_P, // =
    PHRASE_distant_battle_initial_announcement_C, // =
    PHRASE_distant_battle_first_reminder_P,       // =
    PHRASE_distant_battle_first_reminder_C,       // =
    PHRASE_distant_battle_last_reminder_P,        // =
    PHRASE_distant_battle_last_reminder_C,        // =
    PHRASE_distant_battle_comply_reason_P_A,      // =
                                                  //    PHRASE_distant_battle_comply_reason_P_B, // =
                                                  //    PHRASE_distant_battle_comply_reason_P_C, // =
    PHRASE_distant_battle_comply_reason_C_A,      // =
                                                  //    PHRASE_distant_battle_comply_reason_C_B, // =
                                                  //    PHRASE_distant_battle_comply_reason_C_C, // =
    PHRASE_distant_battle_too_late_reason_P_A,    // =
                                                  //    PHRASE_distant_battle_too_late_reason_P_B, // =
                                                  //    PHRASE_distant_battle_too_late_reason_P_C, // =
    PHRASE_distant_battle_too_late_reason_C_A,    // =
                                                  //    PHRASE_distant_battle_too_late_reason_C_B, // =
                                                  //    PHRASE_distant_battle_too_late_reason_C_C, // =
    PHRASE_distant_battle_refuse_reason_P_A,      // =
                                                  //    PHRASE_distant_battle_refuse_reason_P_B, // =
                                                  //    PHRASE_distant_battle_refuse_reason_P_C, // =
    PHRASE_distant_battle_refuse_reason_C_A,      // =
                                                  //    PHRASE_distant_battle_refuse_reason_C_B, // =
                                                  //    PHRASE_distant_battle_refuse_reason_C_C, // =
    PHRASE_distant_battle_lost_battle_reason_P_A, // =
                                                  //    PHRASE_distant_battle_lost_battle_reason_P_B, // =
                                                  //    PHRASE_distant_battle_lost_battle_reason_P_C, // =
    PHRASE_distant_battle_lost_battle_reason_C_A, // =
                                                  //    PHRASE_distant_battle_lost_battle_reason_C_B, // =
                                                  //    PHRASE_distant_battle_lost_battle_reason_C_C, // =
    PHRASE_distant_battle_no_reason_P_A,          // =
                                                  //    PHRASE_distant_battle_no_reason_P_B, // =
                                                  //    PHRASE_distant_battle_no_reason_P_C, // =
    PHRASE_distant_battle_no_reason_C_A,          // =
                                                  //    PHRASE_distant_battle_no_reason_C_B, // =
                                                  //    PHRASE_distant_battle_no_reason_C_C, // =

    // Requests for goods
    //*****General Request**********************************
    PHRASE_general_request_title_P,                // =
    PHRASE_general_request_title_C,                // =
    PHRASE_general_request_initial_announcement_P, // =
    PHRASE_general_request_initial_announcement_C, // =
    PHRASE_general_request_reminder_P,             // =
    PHRASE_general_request_reminder_C,             // =
    PHRASE_general_request_overdue_P,              // =
    PHRASE_general_request_overdue_C,              // =
    PHRASE_general_request_warning_P,              // =
    PHRASE_general_request_warning_C,              // =
    PHRASE_general_request_comply_reason_P_A,      // =
                                                   //    PHRASE_general_request_comply_reason_P_B, // =
                                                   //    PHRASE_general_request_comply_reason_P_C, // =
    PHRASE_general_request_comply_reason_C_A,      // =
                                                   //    PHRASE_general_request_comply_reason_C_B, // =
                                                   //    PHRASE_general_request_comply_reason_C_C, // =
    PHRASE_general_request_too_late_reason_P_A,    // =
                                                   //    PHRASE_general_request_too_late_reason_P_B, // =
                                                   //    PHRASE_general_request_too_late_reason_P_C, // =
    PHRASE_general_request_too_late_reason_C_A,    // =
                                                   //    PHRASE_general_request_too_late_reason_C_B, // =
                                                   //    PHRASE_general_request_too_late_reason_C_C, // =
    PHRASE_general_request_refuse_reason_P_A,      // =
                                                   //    PHRASE_general_request_refuse_reason_P_B, // =
                                                   //    PHRASE_general_request_refuse_reason_P_C, // =
    PHRASE_general_request_refuse_reason_C_A,      // =
                                                   //    PHRASE_general_request_refuse_reason_C_B, // =
                                                   //    PHRASE_general_request_refuse_reason_C_C, // =
    PHRASE_general_request_no_reason_P_A,          // =
                                                   //    PHRASE_general_request_no_reason_P_B, // =
                                                   //    PHRASE_general_request_no_reason_P_C, // =
    PHRASE_general_request_no_reason_C_A,          // =
                                                   //    PHRASE_general_request_no_reason_C_B, // =
                                                   //    PHRASE_general_request_no_reason_C_C, // =

    //*****Great Festival - God x**********************************
    PHRASE_great_festival_title_P,                // =
    PHRASE_great_festival_title_C,                // =
    PHRASE_great_festival_initial_announcement_P, // =
    PHRASE_great_festival_initial_announcement_C, // =
    PHRASE_great_festival_reminder_P,             // =
    PHRASE_great_festival_reminder_C,             // =
    PHRASE_great_festival_overdue_P,              // =
    PHRASE_great_festival_overdue_C,              // =
    PHRASE_great_festival_warning_P,              // =
    PHRASE_great_festival_warning_C,              // =
    PHRASE_great_festival_comply_reason_P_A,      // =
                                                  //    PHRASE_great_festival_comply_reason_P_B, // =
                                                  //    PHRASE_great_festival_comply_reason_P_C, // =
    PHRASE_great_festival_comply_reason_C_A,      // =
                                                  //    PHRASE_great_festival_comply_reason_C_B, // =
                                                  //    PHRASE_great_festival_comply_reason_C_C, // =
    PHRASE_great_festival_too_late_reason_P_A,    // =
                                                  //    PHRASE_great_festival_too_late_reason_P_B, // =
                                                  //    PHRASE_great_festival_too_late_reason_P_C, // =
    PHRASE_great_festival_too_late_reason_C_A,    // =
                                                  //    PHRASE_great_festival_too_late_reason_C_B, // =
                                                  //    PHRASE_great_festival_too_late_reason_C_C, // =
    PHRASE_great_festival_refuse_reason_P_A,      // =
                                                  //    PHRASE_great_festival_refuse_reason_P_B, // =
                                                  //    PHRASE_great_festival_refuse_reason_P_C, // =
    PHRASE_great_festival_refuse_reason_C_A,      // =
                                                  //    PHRASE_great_festival_refuse_reason_C_B, // =
                                                  //    PHRASE_great_festival_refuse_reason_C_C, // =
    PHRASE_great_festival_no_reason_P_A,          // =
                                                  //    PHRASE_great_festival_no_reason_P_B, // =
                                                  //    PHRASE_great_festival_no_reason_P_C, // =
    PHRASE_great_festival_no_reason_C_A,          // =
                                                  //    PHRASE_great_festival_no_reason_C_B, // =
                                                  //    PHRASE_great_festival_no_reason_C_C, // =

    //*****Construction Project**********************************
    PHRASE_project_title_P,                // =
    PHRASE_project_title_C,                // =
    PHRASE_project_initial_announcement_P, // =
    PHRASE_project_initial_announcement_C, // =
    PHRASE_project_reminder_P,             // =
    PHRASE_project_reminder_C,             // =
    PHRASE_project_overdue_P,              // =
    PHRASE_project_overdue_C,              // =
    PHRASE_project_warning_P,              // =
    PHRASE_project_warning_C,              // =
    PHRASE_project_comply_reason_P_A,      // =
                                           //    PHRASE_project_comply_reason_P_B, // =
                                           //    PHRASE_project_comply_reason_P_C, // =
    PHRASE_project_comply_reason_C_A,      // =
                                           //    PHRASE_project_comply_reason_C_B, // =
                                           //    PHRASE_project_comply_reason_C_C, // =
    PHRASE_project_too_late_reason_P_A,    // =
                                           //    PHRASE_project_too_late_reason_P_B, // =
                                           //    PHRASE_project_too_late_reason_P_C, // =
    PHRASE_project_too_late_reason_C_A,    // =
                                           //    PHRASE_project_too_late_reason_C_B, // =
                                           //    PHRASE_project_too_late_reason_C_C, // =
    PHRASE_project_refuse_reason_P_A,      // =
                                           //    PHRASE_project_refuse_reason_P_B, // =
                                           //    PHRASE_project_refuse_reason_P_C, // =
    PHRASE_project_refuse_reason_C_A,      // =
                                           //    PHRASE_project_refuse_reason_C_B, // =
                                           //    PHRASE_project_refuse_reason_C_C, // =
    PHRASE_project_no_reason_P_A,          // =
                                           //    PHRASE_project_no_reason_P_B, // =
                                           //    PHRASE_project_no_reason_P_C, // =
    PHRASE_project_no_reason_C_A,          // =
                                           //    PHRASE_project_no_reason_C_B, // =
                                           //    PHRASE_project_no_reason_C_C, // =

    //*****Famine Relief**********************************
    PHRASE_famine_title_P,                // =
    PHRASE_famine_title_C,                // =
    PHRASE_famine_initial_announcement_P, // =
    PHRASE_famine_initial_announcement_C, // =
    PHRASE_famine_reminder_P,             // =
    PHRASE_famine_reminder_C,             // =
    PHRASE_famine_overdue_P,              // =
    PHRASE_famine_overdue_C,              // =
    PHRASE_famine_warning_P,              // =
    PHRASE_famine_warning_C,              // =
    PHRASE_famine_comply_reason_P_A,      // =
                                          //    PHRASE_famine_comply_reason_P_B, // =
                                          //    PHRASE_famine_comply_reason_P_C, // =
    PHRASE_famine_comply_reason_C_A,      // =
                                          //    PHRASE_famine_comply_reason_C_B, // =
                                          //    PHRASE_famine_comply_reason_C_C, // =
    PHRASE_famine_too_late_reason_P_A,    // =
                                          //    PHRASE_famine_too_late_reason_P_B, // =
                                          //    PHRASE_famine_too_late_reason_P_C, // =
    PHRASE_famine_too_late_reason_C_A,    // =
                                          //    PHRASE_famine_too_late_reason_C_B, // =
                                          //    PHRASE_famine_too_late_reason_C_C, // =
    PHRASE_famine_refuse_reason_P_A,      // =
                                          //    PHRASE_famine_refuse_reason_P_B, // =
                                          //    PHRASE_famine_refuse_reason_P_C, // =
    PHRASE_famine_refuse_reason_C_A,      // =
                                          //    PHRASE_famine_refuse_reason_C_B, // =
                                          //    PHRASE_famine_refuse_reason_C_C, // =
    PHRASE_famine_no_reason_P_A,          // =
                                          //    PHRASE_famine_no_reason_P_B, // =
                                          //    PHRASE_famine_no_reason_P_C, // =
    PHRASE_famine_no_reason_C_A,          // =
                                          //    PHRASE_famine_no_reason_C_B, // =
                                          //    PHRASE_famine_no_reason_C_C, // =

    //*****Threat**********************************
    PHRASE_threat_title_P,                // =
    PHRASE_threat_title_C,                // =
    PHRASE_threat_initial_announcement_P, // =
    PHRASE_threat_initial_announcement_C, // =
    PHRASE_threat_reminder_P,             // =
    PHRASE_threat_reminder_C,             // =
    PHRASE_threat_overdue_P,              // =
    PHRASE_threat_overdue_C,              // =
    PHRASE_threat_warning_P,              // =
    PHRASE_threat_warning_C,              // =
    PHRASE_threat_comply_reason_P_A,      // =
                                          //    PHRASE_threat_comply_reason_P_B, // =
                                          //    PHRASE_threat_comply_reason_P_C, // =
    PHRASE_threat_comply_reason_C_A,      // =
                                          //    PHRASE_threat_comply_reason_C_B, // =
                                          //    PHRASE_threat_comply_reason_C_C, // =
    PHRASE_threat_too_late_reason_P_A,    // =
                                          //    PHRASE_threat_too_late_reason_P_B, // =
                                          //    PHRASE_threat_too_late_reason_P_C, // =
    PHRASE_threat_too_late_reason_C_A,    // =
                                          //    PHRASE_threat_too_late_reason_C_B, // =
                                          //    PHRASE_threat_too_late_reason_C_C, // =
    PHRASE_threat_refuse_reason_P_A,      // =
                                          //    PHRASE_threat_refuse_reason_P_B, // =
                                          //    PHRASE_threat_refuse_reason_P_C, // =
    PHRASE_threat_refuse_reason_C_A,      // =
                                          //    PHRASE_threat_refuse_reason_C_B, // =
                                          //    PHRASE_threat_refuse_reason_C_C, // =
    PHRASE_threat_no_reason_P_A,          // =
                                          //    PHRASE_threat_no_reason_P_B, // =
                                          //    PHRASE_threat_no_reason_P_C, // =
    PHRASE_threat_no_reason_C_A,          // =
                                          //    PHRASE_threat_no_reason_C_B, // =
                                          //    PHRASE_threat_no_reason_C_C, // =

    // CITY STATUS CHANGING EVENTS
    //*****Egyptian City Falls**********************************DONE TO HERE
    PHRASE_eg_city_falls_title,                // =
    PHRASE_eg_city_falls_initial_announcement, // =
    PHRASE_eg_city_falls_reason_A,             // =
                                               //    PHRASE_eg_city_falls_reason_B, // =
                                               //    PHRASE_eg_city_falls_reason_C, // =
    PHRASE_eg_city_falls_no_reason_A,          // =
                                               //    PHRASE_eg_city_falls_no_reason_B, // =
                                               //    PHRASE_eg_city_falls_no_reason_C, // =

    //*****Foreign City Conquered**********************************
    PHRASE_foreign_city_conquered_title,                // =
    PHRASE_foreign_city_conquered_initial_announcement, // =
    PHRASE_foreign_city_conquered_reason_A,             // =
                                                        //    PHRASE_foreign_city_conquered_reason_B, // =
                                                        //    PHRASE_foreign_city_conquered_reason_C, // =
    PHRASE_foreign_city_conquered_no_reason_A,          // =
                                                        //    PHRASE_foreign_city_conquered_no_reason_B, // =
                                                        //    PHRASE_foreign_city_conquered_no_reason_C, // =

    //*****Trade Route becomes available**********************************
    PHRASE_route_opened_title,                // =
    PHRASE_route_opened_initial_announcement, // =
    PHRASE_route_opened_reason_A,             // =
                                              //    PHRASE_route_opened_reason_B, // =
                                              //    PHRASE_route_opened_reason_C, // =
    PHRASE_route_opened_no_reason_A,          // =
                                              //    PHRASE_route_opened_no_reason_B, // =
                                              //    PHRASE_route_opened_no_reason_C, // =

    //*****Trade Route Shuts Down**********************************
    PHRASE_route_closed_title,                // =
    PHRASE_route_closed_initial_announcement, // =
    PHRASE_route_closed_reason_A,             // =
                                              //    PHRASE_route_closed_reason_B, // =
                                              //    PHRASE_route_closed_reason_C, // =
    PHRASE_route_closed_no_reason_A,          // =
                                              //    PHRASE_route_closed_no_reason_B, // =
                                              //    PHRASE_route_closed_no_reason_C, // =

    //*****Trade City under Siege**********************************
    PHRASE_trade_city_siege_title,
    PHRASE_trade_city_siege_announcement,
    PHRASE_trade_city_siege_reason_A,
    PHRASE_trade_city_siege_reason_B,
    PHRASE_trade_city_siege_reason_C,
    PHRASE_trade_city_siege_no_reason_A,
    PHRASE_trade_city_siege_no_reason_B,
    PHRASE_trade_city_siege_no_reason_C,// =

    // MESSAGE + TRIGGER EVENTS
    //*****Egyptian City Saved**********************************
    PHRASE_eg_city_saved_title,                // =
    PHRASE_eg_city_saved_initial_announcement, // =
    PHRASE_eg_city_saved_reason_A,             // =
                                               //    PHRASE_eg_city_saved_reason_B, // =
                                               //    PHRASE_eg_city_saved_reason_C, // =
    PHRASE_eg_city_saved_no_reason_A,          // =
                                               //    PHRASE_eg_city_saved_no_reason_B, // =
                                               //    PHRASE_eg_city_saved_no_reason_C, // =

    //*****Distant Battle Won**********************************
    PHRASE_battle_won_title,                // =
    PHRASE_battle_won_initial_announcement, // =
    PHRASE_battle_won_reason_A,             // =
                                            //    PHRASE_battle_won_reason_B, // =
                                            //    PHRASE_battle_won_reason_C, // =
    PHRASE_battle_won_no_reason_A,          // =
                                            //    PHRASE_battle_won_no_reason_B, // =
                                            //    PHRASE_battle_won_no_reason_C, // =

    //*****Distant Battle Lost**********************************
    PHRASE_battle_lost_title,                // =
    PHRASE_battle_lost_initial_announcement, // =
    PHRASE_battle_lost_reason_A,             // =
                                             //    PHRASE_battle_lost_reason_B, // =
                                             //    PHRASE_battle_lost_reason_C, // =
    PHRASE_battle_lost_no_reason_A,          // =
                                             //    PHRASE_battle_lost_no_reason_B, // =
                                             //    PHRASE_battle_lost_no_reason_C, // =

    //*****Acknowledgement**********************************
    PHRASE_acknowledgement_title,                // =
    PHRASE_acknowledgement_initial_announcement, // =
    PHRASE_acknowledgement_reason_A,             // =
                                                 //    PHRASE_acknowledgement_reason_B, // =
                                                 //    PHRASE_acknowledgement_reason_C, // =
    PHRASE_acknowledgement_no_reason_A,          // =
                                                 //    PHRASE_acknowledgement_no_reason_B, // =
                                                 //    PHRASE_acknowledgement_no_reason_C, // =

    // INVASIONS
    //*****Pharaoh Attacks******************************************
    PHRASE_pharaoh_attacks_you_title,                  // =
    PHRASE_pharaoh_attacks_you_initial_announcement,   // =
    PHRASE_pharaoh_attacks_you_2year_reminder,         // =
    PHRASE_pharaoh_attacks_you_1year_reminder,         // =
    PHRASE_pharaoh_attacks_you_6month_warning,         // =
    PHRASE_pharaoh_attacks_you_1month_warning,         // =
    PHRASE_pharaoh_attacks_you_city_attacked_alert,    // =
    PHRASE_pharaoh_attacks_you_reason_A,               // =
                                                       //    PHRASE_pharaoh_attacks_you_reason_B, // =
                                                       //    PHRASE_pharaoh_attacks_you_reason_C, // =
    PHRASE_pharaoh_attacks_you_no_reason_A,            // =
                                                       //    PHRASE_pharaoh_attacks_you_no_reason_B, // =
                                                       //    PHRASE_pharaoh_attacks_you_no_reason_C, // =
    PHRASE_pharaoh_attacks_you_because_of_low_kingdom, // =

    //*****Egyptian Army Attacks*************************************
    PHRASE_eg_city_attacks_you_title,                  // =
    PHRASE_eg_city_attacks_you_initial_announcement,   // =
    PHRASE_eg_city_attacks_you_2year_reminder,         // =
    PHRASE_eg_city_attacks_you_1year_reminder,         // =
    PHRASE_eg_city_attacks_you_6month_warning,         // =
    PHRASE_eg_city_attacks_you_1month_warning,         // =
    PHRASE_eg_city_attacks_you_city_attacked_alert,    // =
    PHRASE_eg_city_attacks_you_reason_A,               // =
                                                       //    PHRASE_eg_city_attacks_you_reason_B, // =
                                                       //    PHRASE_eg_city_attacks_you_reason_C, // =
    PHRASE_eg_city_attacks_you_no_reason_A,            // =
                                                       //    PHRASE_eg_city_attacks_you_no_reason_B, // =
                                                       //    PHRASE_eg_city_attacks_you_no_reason_C, // =
    PHRASE_eg_city_attacks_you_because_of_low_kingdom, // =

    //*****Foreign Army Attacks*************************************
    PHRASE_foreign_army_attacks_you_title,                // =
    PHRASE_foreign_army_attacks_you_initial_announcement, // =
    PHRASE_foreign_army_attacks_you_2year_reminder,       // =
    PHRASE_foreign_army_attacks_you_1year_reminder,       // =
    PHRASE_foreign_army_attacks_you_6month_warning,       // =
    PHRASE_foreign_army_attacks_you_1month_Warning,       // =
    PHRASE_foreign_army_attacks_you_city_attacked_alert,  // =
    PHRASE_foreign_army_attacks_you_reason_A,             // =
                                                          //    PHRASE_foreign_army_attacks_you_reason_B, // =
                                                          //    PHRASE_foreign_army_attacks_you_reason_C, // =
    PHRASE_foreign_army_attacks_you_no_reason_A,          // =
                                                          //    PHRASE_foreign_army_attacks_you_no_reason_B, // =
                                                          //    PHRASE_foreign_army_attacks_you_no_reason_C, // =

    // OTHER EVENTS
    //*******Favor (Kingdom Rating) changes*****************************
    PHRASE_rating_change_title_I,                // =
    PHRASE_rating_change_initial_announcement_I, // =
    PHRASE_rating_change_reason_I_A,             // =
                                                 //    PHRASE_rating_change_reason_I_B, // =
                                                 //    PHRASE_rating_change_reason_I_C, // =
    PHRASE_rating_change_no_reason_I_A,          // =
                                                 //    PHRASE_rating_change_no_reason_I_B, // =
                                                 //    PHRASE_rating_change_no_reason_I_C, // =
    PHRASE_rating_change_title_D,                // =
    PHRASE_rating_change_initial_announcement_D, // =
    PHRASE_rating_change_reason_D_A,             // =
                                                 //    PHRASE_rating_change_reason_D_B, // =
                                                 //    PHRASE_rating_change_reason_D_C, // =
    PHRASE_rating_change_no_reason_D_A,          // =
                                                 //    PHRASE_rating_change_no_reason_D_B, // =
                                                 //    PHRASE_rating_change_no_reason_D_C, // =

    //******Price Changes**************************************
    PHRASE_price_change_title_I,                // =
    PHRASE_price_change_initial_announcement_I, // =
    PHRASE_price_change_reason_I_A,             // =
                                                //    PHRASE_price_change_reason_I_B, // =
                                                //    PHRASE_price_change_reason_I_C, // =
    PHRASE_price_change_no_reason_I_A,          // =
                                                //    PHRASE_price_change_no_reason_I_B, // =
                                                //    PHRASE_price_change_no_reason_I_C, // =
    PHRASE_price_change_title_D,                // =
    PHRASE_price_change_initial_announcement_D, // =
    PHRASE_price_change_reason_D_A,             // =
                                                //    PHRASE_price_change_reason_D_B, // =
                                                //    PHRASE_price_change_reason_D_C, // =
    PHRASE_price_change_no_reason_D_A,          // =
                                                //    PHRASE_price_change_no_reason_D_B, // =
                                                //    PHRASE_price_change_no_reason_D_C, // =

    //*****Demand Changes**************************
    PHRASE_demand_change_title_I,                // =
    PHRASE_demand_change_initial_announcement_I, // =
    PHRASE_demand_change_reason_I_A,             // =
                                                 //    PHRASE_demand_change_reason_I_B, // =
                                                 //    PHRASE_demand_change_reason_I_C, // =
    PHRASE_demand_change_no_reason_I_A,          // =
                                                 //    PHRASE_demand_change_no_reason_I_B, // =
                                                 //    PHRASE_demand_change_no_reason_I_C, // =
    PHRASE_demand_change_title_D,                // =
    PHRASE_demand_change_initial_announcement_D, // =
    PHRASE_demand_change_reason_D_A,             // =
                                                 //    PHRASE_demand_change_reason_D_B, // =
                                                 //    PHRASE_demand_change_reason_D_C, // =
    PHRASE_demand_change_no_reason_D_A,          // =
                                                 //    PHRASE_demand_change_no_reason_D_B, // =
                                                 //    PHRASE_demand_change_no_reason_D_C, // =

    //*****Earthquake**************************************
    PHRASE_earthquake_title,                // =
    PHRASE_earthquake_initial_announcement, // =
    PHRASE_earthquake_reason_A,             // =
                                            //    PHRASE_earthquake_reason_B, // =
                                            //    PHRASE_earthquake_reason_C, // =
    PHRASE_earthquake_no_reason_A,          // =
                                            //    PHRASE_earthquake_no_reason_B, // =
                                            //    PHRASE_earthquake_no_reason_C, // =

    //*****Sea trade problem/Stormy Seas**************************************
    PHRASE_stormy_seas_title,                // =
    PHRASE_stormy_seas_initial_announcement, // =
    PHRASE_stormy_seas_reason_A,             // =
                                             //    PHRASE_stormy_seas_reason_B, // =
                                             //    PHRASE_stormy_seas_reason_C, // =
    PHRASE_stormy_seas_no_reason_A,          // =
                                             //    PHRASE_stormy_seas_no_reason_B, // =
                                             //    PHRASE_stormy_seas_no_reason_C, // =

    //*****Land trade problem/Sandstorms**************************************
    PHRASE_sandstorm_title,                // =
    PHRASE_sandstorm_initial_announcement, // =
    PHRASE_sandstorm_reason_A,             // =
                                           //    PHRASE_sandstorm_reason_B, // =
                                           //    PHRASE_sandstorm_reason_C, // =
    PHRASE_sandstorm_no_reason_A,          // =
                                           //    PHRASE_sandstorm_no_reason_B, // =
                                           //    PHRASE_sandstorm_no_reason_C, // =

    //*****Wage change**************************************
    PHRASE_wage_change_title_I,                // =
    PHRASE_wage_change_initial_announcement_I, // =
    PHRASE_wage_change_reason_I_A,             // =
                                               //    PHRASE_wage_change_reason_I_B, // =
                                               //    PHRASE_wage_change_reason_I_C, // =
    PHRASE_wage_change_no_reason_I_A,          // =
                                               //    PHRASE_wage_change_no_reason_I_B, // =
                                               //    PHRASE_wage_change_no_reason_I_C, // =
    PHRASE_wage_change_title_D,                // =
    PHRASE_wage_change_initial_announcement_D, // =
    PHRASE_wage_change_reason_D_A,             // =
                                               //    PHRASE_wage_change_reason_D_B, // =
                                               //    PHRASE_wage_change_reason_D_C, // =
    PHRASE_wage_change_no_reason_D_A,          // =
                                               //    PHRASE_wage_change_no_reason_D_B, // =
                                               //    PHRASE_wage_change_no_reason_D_C, // =

    //*****Contaminated water**************************************
    PHRASE_bad_water_title,                // =
    PHRASE_bad_water_initial_announcement, // =
    PHRASE_bad_water_reason_A,             // =
                                           //    PHRASE_bad_water_reason_B, // =
                                           //    PHRASE_bad_water_reason_C, // =
    PHRASE_bad_water_no_reason_A,          // =
                                           //    PHRASE_bad_water_no_reason_B, // =
                                           //    PHRASE_bad_water_no_reason_C, // =

    //*****Gold mine collapse**************************************
    PHRASE_goldmine_cavein_title,                // =
    PHRASE_goldmine_cavein_initial_announcement, // =
    PHRASE_goldmine_cavein_reason_A,             // =
                                                 //    PHRASE_goldmine_cavein_reason_B, // =
                                                 //    PHRASE_goldmine_cavein_reason_C, // =
    PHRASE_goldmine_cavein_no_reason_A,          // =
                                                 //    PHRASE_goldmine_cavein_no_reason_B, // =
                                                 //    PHRASE_goldmine_cavein_no_reason_C, // =

    //*****landslides???????????????????????????
    PHRASE_landslide_title,                // =
    PHRASE_landslide_initial_announcement, // =
    PHRASE_landslide_reason_A,             // =
                                           //    PHRASE_landslide_reason_B, // =
                                           //    PHRASE_landslide_reason_C, // =
    PHRASE_landslide_no_reason_A,          // =
                                           //    PHRASE_landslide_no_reason_B, // =
                                           //    PHRASE_landslide_no_reason_C, // =

    //*****Flood fails******************************************
    PHRASE_flood_fails_title,                // =
    PHRASE_flood_fails_initial_announcement, // =
    PHRASE_flood_fails_reason_A,             // =
                                             //    PHRASE_flood_fails_reason_B, // =
                                             //    PHRASE_flood_fails_reason_C, // =
    PHRASE_flood_fails_no_reason_A,          // =
                                             //    PHRASE_flood_fails_no_reason_B, // =
                                             //    PHRASE_flood_fails_no_reason_C, // =

    //*****Perfect Flood******************************
    PHRASE_perfect_flood_title,                // =
    PHRASE_perfect_flood_initial_announcement, // =
    PHRASE_perfect_flood_reason_A,             // =
                                               //    PHRASE_perfect_flood_reason_B, // =
                                               //    PHRASE_perfect_flood_reason_C, // =
    PHRASE_perfect_flood_no_reason_A,          // =
                                               //    PHRASE_perfect_flood_no_reason_B, // =
                                               //    PHRASE_perfect_flood_no_reason_C, // =

    //*****Bedouin Attack******************************************
    PHRASE_bedouin_attacks_you_title,                // =
    PHRASE_bedouin_attacks_you_initial_announcement, // =
    PHRASE_bedouin_attacks_you_2year_reminder,       // =
    PHRASE_bedouin_attacks_you_1year_reminder,       // =
    PHRASE_bedouin_attacks_you_6month_warning,       // =
    PHRASE_bedouin_attacks_you_1month_warning,       // =
    PHRASE_bedouin_attacks_you_city_attacked_alert,  // =
    PHRASE_bedouin_attacks_you_reason_A,             // =
                                                     //    PHRASE_bedouin_attacks_you_reason_B, // =
                                                     //    PHRASE_bedouin_attacks_you_reason_C, // =
    PHRASE_bedouin_attacks_you_no_reason_A,          // =
                                                     //    PHRASE_bedouin_attacks_you_no_reason_B, // =
                                                     //    PHRASE_bedouin_attacks_you_no_reason_C, // =

    //*****Gifts******************************************

    PHRASE_gift_title_P,              // =
    PHRASE_gift_title_C,              // =
    PHRASE_gift_granted_P,            // =
    PHRASE_gift_granted_C,            // =
    PHRASE_gift_cash_granted_P,       // =
    PHRASE_gift_cash_granted_C,       // =
    PHRASE_gift_partial_space_P,      // =
    PHRASE_gift_partial_space_C,      // =
    PHRASE_gift_insufficient_space_P, // =
    PHRASE_gift_insufficient_space_C, // =
    PHRASE_gift_last_chance_P,        // =
    PHRASE_gift_last_chance_C,        // =
    PHRASE_gift_forfeited_P,          // =
    PHRASE_gift_forfeited_C,          // =
    PHRASE_gift_accepted_P,           // =
    PHRASE_gift_accepted_C,           // =
    PHRASE_gift_cash_accepted_P,      // =
    PHRASE_gift_cash_accepted_C,      // =
    PHRASE_gift_postponed_P,          // =
    PHRASE_gift_postponed_C,          // =
    PHRASE_gift_refused_P,            // =
    PHRASE_gift_refused_C,            // =
    PHRASE_gift_accepted_reason_P_A,  // =
                                      //    PHRASE_gift_accepted_reason_P_B, // =
                                      //    PHRASE_gift_accepted_reason_P_C, // =
    PHRASE_gift_accepted_reason_C_A,  // =
                                      //    PHRASE_gift_accepted_reason_C_B, // =
                                      //    PHRASE_gift_accepted_reason_C_C, // =
    PHRASE_gift_forfeited_reason_P_A, // =
                                      //    PHRASE_gift_forfeited_reason_P_B, // =
                                      //    PHRASE_gift_forfeited_reason_P_C, // =
    PHRASE_gift_forfeited_reason_C_A, // =
                                      //    PHRASE_gift_forfeited_reason_C_B, // =
                                      //    PHRASE_gift_forfeited_reason_C_C, // =
    PHRASE_gift_refused_reason_P_A,   // =
                                      //    PHRASE_gift_refused_reason_P_B, // =
                                      //    PHRASE_gift_refused_reason_P_C, // =
    PHRASE_gift_refused_reason_C_A,   // =
                                      //    PHRASE_gift_refused_reason_C_B, // =
                                      //    PHRASE_gift_refused_reason_C_C, // =
    PHRASE_gift_no_reason_P_A,        // =
                                      //    PHRASE_gift_no_reason_P_B, // =
                                      //    PHRASE_gift_no_reason_P_C, // =
    PHRASE_gift_no_reason_C_A,        // =
                                      //    PHRASE_gift_no_reason_C_B, // =
                                      //    PHRASE_gift_no_reason_C_C, // =

    //********* enemy army disembarking text ********
    PHRASE_pharaoh_attacks_you_disembarked_alert,      // =
    PHRASE_eg_city_attacks_you_disembarked_alert,      // =
    PHRASE_foreign_army_attacks_you_disembarked_alert, // =
    PHRASE_bedouin_attacks_you_disembarked_alert,      // =

    PHRASE_egyptian_city_attacked_comply_reason_P_B,      // =
    PHRASE_egyptian_city_attacked_comply_reason_P_C,      // =
    PHRASE_egyptian_city_attacked_comply_reason_C_B,      // =
    PHRASE_egyptian_city_attacked_comply_reason_C_C,      // =
    PHRASE_egyptian_city_attacked_too_late_reason_P_B,    // =
    PHRASE_egyptian_city_attacked_too_late_reason_P_C,    // =
    PHRASE_egyptian_city_attacked_too_late_reason_C_B,    // =
    PHRASE_egyptian_city_attacked_too_late_reason_C_C,    // =
    PHRASE_egyptian_city_attacked_refuse_reason_P_B,      // =
    PHRASE_egyptian_city_attacked_refuse_reason_P_C,      // =
    PHRASE_egyptian_city_attacked_refuse_reason_C_B,      // =
    PHRASE_egyptian_city_attacked_refuse_reason_C_C,      // =
    PHRASE_egyptian_city_attacked_lost_battle_reason_P_B, // =
    PHRASE_egyptian_city_attacked_lost_battle_reason_P_C, // =
    PHRASE_egyptian_city_attacked_lost_battle_reason_C_B, // =
    PHRASE_egyptian_city_attacked_lost_battle_reason_C_C, // =
    PHRASE_egyptian_city_attacked_no_reason_P_B,          // =
    PHRASE_egyptian_city_attacked_no_reason_P_C,          // =
    PHRASE_egyptian_city_attacked_no_reason_C_B,          // =
    PHRASE_egyptian_city_attacked_no_reason_C_C,          // =
    PHRASE_distant_battle_comply_reason_P_B,              // =
    PHRASE_distant_battle_comply_reason_P_C,              // =
    PHRASE_distant_battle_comply_reason_C_B,              // =
    PHRASE_distant_battle_comply_reason_C_C,              // =
    PHRASE_distant_battle_too_late_reason_P_B,            // =
    PHRASE_distant_battle_too_late_reason_P_C,            // =
    PHRASE_distant_battle_too_late_reason_C_B,            // =
    PHRASE_distant_battle_too_late_reason_C_C,            // =
    PHRASE_distant_battle_refuse_reason_P_B,              // =
    PHRASE_distant_battle_refuse_reason_P_C,              // =
    PHRASE_distant_battle_refuse_reason_C_B,              // =
    PHRASE_distant_battle_refuse_reason_C_C,              // =
    PHRASE_distant_battle_lost_battle_reason_P_B,         // =
    PHRASE_distant_battle_lost_battle_reason_P_C,         // =
    PHRASE_distant_battle_lost_battle_reason_C_B,         // =
    PHRASE_distant_battle_lost_battle_reason_C_C,         // =
    PHRASE_distant_battle_no_reason_P_B,                  // =
    PHRASE_distant_battle_no_reason_P_C,                  // =
    PHRASE_distant_battle_no_reason_C_B,                  // =
    PHRASE_distant_battle_no_reason_C_C,                  // =
    PHRASE_general_request_comply_reason_P_B,             // =
    PHRASE_general_request_comply_reason_P_C,             // =
    PHRASE_general_request_comply_reason_C_B,             // =
    PHRASE_general_request_comply_reason_C_C,             // =
    PHRASE_general_request_too_late_reason_P_B,           // =
    PHRASE_general_request_too_late_reason_P_C,           // =
    PHRASE_general_request_too_late_reason_C_B,           // =
    PHRASE_general_request_too_late_reason_C_C,           // =
    PHRASE_general_request_refuse_reason_P_B,             // =
    PHRASE_general_request_refuse_reason_P_C,             // =
    PHRASE_general_request_refuse_reason_C_B,             // =
    PHRASE_general_request_refuse_reason_C_C,             // =
    PHRASE_general_request_no_reason_P_B,                 // =
    PHRASE_general_request_no_reason_P_C,                 // =
    PHRASE_general_request_no_reason_C_B,                 // =
    PHRASE_general_request_no_reason_C_C,                 // =
    PHRASE_great_festival_comply_reason_P_B,              // =
    PHRASE_great_festival_comply_reason_P_C,              // =
    PHRASE_great_festival_comply_reason_C_B,              // =
    PHRASE_great_festival_comply_reason_C_C,              // =
    PHRASE_great_festival_too_late_reason_P_B,            // =
    PHRASE_great_festival_too_late_reason_P_C,            // =
    PHRASE_great_festival_too_late_reason_C_B,            // =
    PHRASE_great_festival_too_late_reason_C_C,            // =
    PHRASE_great_festival_refuse_reason_P_B,              // =
    PHRASE_great_festival_refuse_reason_P_C,              // =
    PHRASE_great_festival_refuse_reason_C_B,              // =
    PHRASE_great_festival_refuse_reason_C_C,              // =
    PHRASE_great_festival_no_reason_P_B,                  // =
    PHRASE_great_festival_no_reason_P_C,                  // =
    PHRASE_great_festival_no_reason_C_B,                  // =
    PHRASE_great_festival_no_reason_C_C,                  // =
    PHRASE_project_comply_reason_P_B,                     // =
    PHRASE_project_comply_reason_P_C,                     // =
    PHRASE_project_comply_reason_C_B,                     // =
    PHRASE_project_comply_reason_C_C,                     // =
    PHRASE_project_too_late_reason_P_B,                   // =
    PHRASE_project_too_late_reason_P_C,                   // =
    PHRASE_project_too_late_reason_C_B,                   // =
    PHRASE_project_too_late_reason_C_C,                   // =
    PHRASE_project_refuse_reason_P_B,                     // =
    PHRASE_project_refuse_reason_P_C,                     // =
    PHRASE_project_refuse_reason_C_B,                     // =
    PHRASE_project_refuse_reason_C_C,                     // =
    PHRASE_project_no_reason_P_B,                         // =
    PHRASE_project_no_reason_P_C,                         // =
    PHRASE_project_no_reason_C_B,                         // =
    PHRASE_project_no_reason_C_C,                         // =
    PHRASE_famine_comply_reason_P_B,                      // =
    PHRASE_famine_comply_reason_P_C,                      // =
    PHRASE_famine_comply_reason_C_B,                      // =
    PHRASE_famine_comply_reason_C_C,                      // =
    PHRASE_famine_too_late_reason_P_B,                    // =
    PHRASE_famine_too_late_reason_P_C,                    // =
    PHRASE_famine_too_late_reason_C_B,                    // =
    PHRASE_famine_too_late_reason_C_C,                    // =
    PHRASE_famine_refuse_reason_P_B,                      // =
    PHRASE_famine_refuse_reason_P_C,                      // =
    PHRASE_famine_refuse_reason_C_B,                      // =
    PHRASE_famine_refuse_reason_C_C,                      // =
    PHRASE_famine_no_reason_P_B,                          // =
    PHRASE_famine_no_reason_P_C,                          // =
    PHRASE_famine_no_reason_C_B,                          // =
    PHRASE_famine_no_reason_C_C,                          // =
    PHRASE_threat_comply_reason_P_B,                      // =
    PHRASE_threat_comply_reason_P_C,                      // =
    PHRASE_threat_comply_reason_C_B,                      // =
    PHRASE_threat_comply_reason_C_C,                      // =
    PHRASE_threat_too_late_reason_P_B,                    // =
    PHRASE_threat_too_late_reason_P_C,                    // =
    PHRASE_threat_too_late_reason_C_B,                    // =
    PHRASE_threat_too_late_reason_C_C,                    // =
    PHRASE_threat_refuse_reason_P_B,                      // =
    PHRASE_threat_refuse_reason_P_C,                      // =
    PHRASE_threat_refuse_reason_C_B,                      // =
    PHRASE_threat_refuse_reason_C_C,                      // =
    PHRASE_threat_no_reason_P_B,                          // =
    PHRASE_threat_no_reason_P_C,                          // =
    PHRASE_threat_no_reason_C_B,                          // =
    PHRASE_threat_no_reason_C_C,                          // =
    PHRASE_eg_city_falls_reason_B,                        // =
    PHRASE_eg_city_falls_reason_C,                        // =
    PHRASE_eg_city_falls_no_reason_B,                     // =
    PHRASE_eg_city_falls_no_reason_C,                     // =
    PHRASE_foreign_city_conquered_reason_B,               // =
    PHRASE_foreign_city_conquered_reason_C,               // =
    PHRASE_foreign_city_conquered_no_reason_B,            // =
    PHRASE_foreign_city_conquered_no_reason_C,            // =
    PHRASE_route_opened_reason_B,                         // =
    PHRASE_route_opened_reason_C,                         // =
    PHRASE_route_opened_no_reason_B,                      // =
    PHRASE_route_opened_no_reason_C,                      // =
    PHRASE_route_closed_reason_B,                         // =
    PHRASE_route_closed_reason_C,                         // =
    PHRASE_route_closed_no_reason_B,                      // =
    PHRASE_route_closed_no_reason_C,                      // =
    PHRASE_siege_reason_B,                                // =
    PHRASE_siege_reason_C,                                // =
    PHRASE_siege_no_reason_B,                             // =
    PHRASE_siege_no_reason_C,                             // =
    PHRASE_eg_city_saved_reason_B,                        // =
    PHRASE_eg_city_saved_reason_C,                        // =
    PHRASE_eg_city_saved_no_reason_B,                     // =
    PHRASE_eg_city_saved_no_reason_C,                     // =
    PHRASE_battle_won_reason_B,                           // =
    PHRASE_battle_won_reason_C,                           // =
    PHRASE_battle_won_no_reason_B,                        // =
    PHRASE_battle_won_no_reason_C,                        // =
    PHRASE_battle_lost_reason_B,                          // =
    PHRASE_battle_lost_reason_C,                          // =
    PHRASE_battle_lost_no_reason_B,                       // =
    PHRASE_battle_lost_no_reason_C,                       // =
    PHRASE_acknowledgement_reason_B,                      // =
    PHRASE_acknowledgement_reason_C,                      // =
    PHRASE_acknowledgement_no_reason_B,                   // =
    PHRASE_acknowledgement_no_reason_C,                   // =
    PHRASE_pharaoh_attacks_you_reason_B,                  // =
    PHRASE_pharaoh_attacks_you_reason_C,                  // =
    PHRASE_pharaoh_attacks_you_no_reason_B,               // =
    PHRASE_pharaoh_attacks_you_no_reason_C,               // =
    PHRASE_eg_city_attacks_you_reason_B,                  // =
    PHRASE_eg_city_attacks_you_reason_C,                  // =
    PHRASE_eg_city_attacks_you_no_reason_B,               // =
    PHRASE_eg_city_attacks_you_no_reason_C,               // =
    PHRASE_foreign_army_attacks_you_reason_B,             // =
    PHRASE_foreign_army_attacks_you_reason_C,             // =
    PHRASE_foreign_army_attacks_you_no_reason_B,          // =
    PHRASE_foreign_army_attacks_you_no_reason_C,          // =
    PHRASE_rating_change_reason_I_B,                      // =
    PHRASE_rating_change_reason_I_C,                      // =
    PHRASE_rating_change_no_reason_I_B,                   // =
    PHRASE_rating_change_no_reason_I_C,                   // =
    PHRASE_rating_change_reason_D_B,                      // =
    PHRASE_rating_change_reason_D_C,                      // =
    PHRASE_rating_change_no_reason_D_B,                   // =
    PHRASE_rating_change_no_reason_D_C,                   // =
    PHRASE_price_change_reason_I_B,                       // =
    PHRASE_price_change_reason_I_C,                       // =
    PHRASE_price_change_no_reason_I_B,                    // =
    PHRASE_price_change_no_reason_I_C,                    // =
    PHRASE_price_change_reason_D_B,                       // =
    PHRASE_price_change_reason_D_C,                       // =
    PHRASE_price_change_no_reason_D_B,                    // =
    PHRASE_price_change_no_reason_D_C,                    // =
    PHRASE_demand_change_reason_I_B,                      // =
    PHRASE_demand_change_reason_I_C,                      // =
    PHRASE_demand_change_no_reason_I_B,                   // =
    PHRASE_demand_change_no_reason_I_C,                   // =
    PHRASE_demand_change_reason_D_B,                      // =
    PHRASE_demand_change_reason_D_C,                      // =
    PHRASE_demand_change_no_reason_D_B,                   // =
    PHRASE_demand_change_no_reason_D_C,                   // =
    PHRASE_earthquake_reason_B,                           // =
    PHRASE_earthquake_reason_C,                           // =
    PHRASE_earthquake_no_reason_B,                        // =
    PHRASE_earthquake_no_reason_C,                        // =
    PHRASE_stormy_seas_reason_B,                          // =
    PHRASE_stormy_seas_reason_C,                          // =
    PHRASE_stormy_seas_no_reason_B,                       // =
    PHRASE_stormy_seas_no_reason_C,                       // =
    PHRASE_sandstorm_reason_B,                            // =
    PHRASE_sandstorm_reason_C,                            // =
    PHRASE_sandstorm_no_reason_B,                         // =
    PHRASE_sandstorm_no_reason_C,                         // =
    PHRASE_wage_change_reason_I_B,                        // =
    PHRASE_wage_change_reason_I_C,                        // =
    PHRASE_wage_change_no_reason_I_B,                     // =
    PHRASE_wage_change_no_reason_I_C,                     // =
    PHRASE_wage_change_reason_D_B,                        // =
    PHRASE_wage_change_reason_D_C,                        // =
    PHRASE_wage_change_no_reason_D_B,                     // =
    PHRASE_wage_change_no_reason_D_C,                     // =
    PHRASE_bad_water_reason_B,                            // =
    PHRASE_bad_water_reason_C,                            // =
    PHRASE_bad_water_no_reason_B,                         // =
    PHRASE_bad_water_no_reason_C,                         // =
    PHRASE_goldmine_cavein_reason_B,                      // =
    PHRASE_goldmine_cavein_reason_C,                      // =
    PHRASE_goldmine_cavein_no_reason_B,                   // =
    PHRASE_goldmine_cavein_no_reason_C,                   // =
    PHRASE_landslide_reason_B,                            // =
    PHRASE_landslide_reason_C,                            // =
    PHRASE_landslide_no_reason_B,                         // =
    PHRASE_landslide_no_reason_C,                         // =
    PHRASE_flood_fails_reason_B,                          // =
    PHRASE_flood_fails_reason_C,                          // =
    PHRASE_flood_fails_no_reason_B,                       // =
    PHRASE_flood_fails_no_reason_C,                       // =
    PHRASE_perfect_flood_reason_B,                        // =
    PHRASE_perfect_flood_reason_C,                        // =
    PHRASE_perfect_flood_no_reason_B,                     // =
    PHRASE_perfect_flood_no_reason_C,                     // =
    PHRASE_bedouin_attacks_you_reason_B,                  // =
    PHRASE_bedouin_attacks_you_reason_C,                  // =
    PHRASE_bedouin_attacks_you_no_reason_B,               // =
    PHRASE_bedouin_attacks_you_no_reason_C,               // =
    PHRASE_gift_accepted_reason_P_B,                      // =
    PHRASE_gift_accepted_reason_P_C,                      // =
    PHRASE_gift_accepted_reason_C_B,                      // =
    PHRASE_gift_accepted_reason_C_C,                      // =
    PHRASE_gift_forfeited_reason_P_B,                     // =
    PHRASE_gift_forfeited_reason_P_C,                     // =
    PHRASE_gift_forfeited_reason_C_B,                     // =
    PHRASE_gift_forfeited_reason_C_C,                     // =
    PHRASE_gift_refused_reason_P_B,                       // =
    PHRASE_gift_refused_reason_P_C,                       // =
    PHRASE_gift_refused_reason_C_B,                       // =
    PHRASE_gift_refused_reason_C_C,                       // =
    PHRASE_gift_no_reason_P_B,                            // =
    PHRASE_gift_no_reason_P_C,                            // =
    PHRASE_gift_no_reason_C_B,                            // =
    PHRASE_gift_no_reason_C_C,                            // =

    //******* monument completion congratulations ********
    PHRASE_pyramid_congratulations_title, // =
    PHRASE_pyramid_congratulations,       // =

    PHRASE_stepped_pyramid_congratulations_title, // =
    PHRASE_stepped_pyramid_congratulations,       // =

    PHRASE_bent_pyramid_congratulations_title, // =
    PHRASE_bent_pyramid_congratulations,       // =

    PHRASE_mudbrick_pyramid_congratulations_title, // =
    PHRASE_mudbrick_pyramid_congratulations,       // =

    PHRASE_mastaba_congratulations_title, // =
    PHRASE_mastaba_congratulations,       // =

    PHRASE_sphinx_congratulations_title, // =
    PHRASE_sphinx_congratulations,       // =

    PHRASE_obelisk_congratulations_title, // =
    PHRASE_obelisk_congratulations,       // =

    PHRASE_sun_temple_congratulations_title, // =
    PHRASE_sun_temple_congratulations,       // =

    PHRASE_alex_library_congratulations_title, // =
    PHRASE_alex_library_congratulations,       // =

    PHRASE_abu_simbel_congratulations_title, // =
    PHRASE_abu_simbel_congratulations,       // =

    PHRASE_caesareum_congratulations_title, // =
    PHRASE_caesareum_congratulations,       // =

    PHRASE_lighthouse_congratulations_title, // =
    PHRASE_lighthouse_congratulations,       // =

    PHRASE_mausoleum_congratulations_title, // =
    PHRASE_mausoleum_congratulations,       // =

    PHRASE_smalltomb_congratulations_title, // =
    PHRASE_smalltomb_congratulations,       // =

    PHRASE_medtomb_congratulations_title, // =
    PHRASE_medtomb_congratulations,       // =

    PHRASE_largetomb_congratulations_title, // =
    PHRASE_largetomb_congratulations,       // =

    PHRASE_grandtomb_congratulations_title, // =
    PHRASE_grandtomb_congratulations,       // =

    //******* START OF CLEOPATRA: Troop carryover ********
    PHRASE_troopcarryover_title,                // =
    PHRASE_troopcarryover_initial_announcement, // =
    PHRASE_troopcarryover_inf_only,             // =
    PHRASE_troopcarryover_arch_only,            // =
    PHRASE_troopcarryover_char_only,            // =
    PHRASE_troopcarryover_inf_arch,             // =
    PHRASE_troopcarryover_inf_char,             // =
    PHRASE_troopcarryover_arch_char,            // =
    PHRASE_troopcarryover_all_three,            // =
    PHRASE_pyramid_speedup_title,               // =
    PHRASE_pyramid_speedup_announcement,        // =
    PHRASE_pyramid_minor_speedup_announcement,  // =
    PHRASE_pyramid_speedup_Osiris,              // =
    PHRASE_pyramid_speedup_Ra,                  // =
    PHRASE_pyramid_speedup_Ptah,                // =
    PHRASE_pyramid_speedup_Seth,                // =
    PHRASE_pyramid_speedup_Bast,                // =

    PHRASE_END_OF_EVENT_PHRASES
};
using e_phrase_message_tokens_t
  = token_holder<e_phrase_message, PHRASE_egyptian_city_attacked_title_P, PHRASE_END_OF_EVENT_PHRASES>;
extern const e_phrase_message_tokens_t e_phrase_message_tokens;
