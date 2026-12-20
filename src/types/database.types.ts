export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type Database = {
  public: {
    Tables: {
      profiles: {
        Row: {
          id: string;
          full_name: string;
          display_name: string;
          class_name: string | null;
          username: string;
          must_change_password: boolean;
          avatar_url: string | null;
          role: Database['public']['Enums']['user_role'];
          track: Database['public']['Enums']['study_track'];
          xp: number;
          level: number;
          streak_days: number;
          longest_streak: number;
          last_active_date: string | null;
          is_active: boolean;
          companion: Database['public']['Enums']['companion_kind'];
          companion_chosen_at: string | null;
          companion_outfit: Json;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id: string;
          full_name: string;
          display_name: string;
          class_name?: string | null;
          username: string;
          must_change_password?: boolean;
          avatar_url?: string | null;
          role?: Database['public']['Enums']['user_role'];
          track?: Database['public']['Enums']['study_track'];
          xp?: number;
          level?: number;
          streak_days?: number;
          longest_streak?: number;
          last_active_date?: string | null;
          is_active?: boolean;
          companion?: Database['public']['Enums']['companion_kind'];
          companion_chosen_at?: string | null;
          companion_outfit?: Json;
          created_at?: string;
          updated_at?: string;
        };
        Update: {
          full_name?: string;
          display_name?: string;
          class_name?: string | null;
          avatar_url?: string | null;
          track?: Database['public']['Enums']['study_track'];
        };
        Relationships: [
          {
            foreignKeyName: 'profiles_level_fkey';
            columns: ['level'];
            isOneToOne: false;
            referencedRelation: 'levels';
            referencedColumns: ['level'];
          },
        ];
      };
      levels: {
        Row: {
          level: number;
          title: string;
          min_xp: number;
          badge_icon: string | null;
        };
        Insert: {
          level: number;
          title: string;
          min_xp: number;
          badge_icon?: string | null;
        };
        Update: {
          level?: number;
          title?: string;
          min_xp?: number;
          badge_icon?: string | null;
        };
        Relationships: [];
      };
      topics: {
        Row: {
          id: string;
          code: string;
          title: string;
          slug: string;
          description: string;
          track: Database['public']['Enums']['topic_track'];
          grade_level: number;
          icon: string | null;
          order_index: number;
          is_published: boolean;
          created_by: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          code: string;
          title: string;
          slug: string;
          description?: string;
          track?: Database['public']['Enums']['topic_track'];
          grade_level?: number;
          icon?: string | null;
          order_index?: number;
          is_published?: boolean;
          created_by?: string | null;
        };
        Update: {
          code?: string;
          title?: string;
          slug?: string;
          description?: string;
          track?: Database['public']['Enums']['topic_track'];
          grade_level?: number;
          icon?: string | null;
          order_index?: number;
          is_published?: boolean;
        };
        Relationships: [];
      };
      lessons: {
        Row: {
          id: string;
          topic_id: string;
          title: string;
          slug: string;
          summary: string;
          content_md: string;
          estimated_minutes: number;
          xp_reward: number;
          order_index: number;
          is_published: boolean;
          is_key_lesson: boolean;
          attachments: Json;
          created_by: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          topic_id: string;
          title: string;
          slug: string;
          summary?: string;
          content_md: string;
          estimated_minutes?: number;
          xp_reward?: number;
          order_index?: number;
          is_published?: boolean;
          is_key_lesson?: boolean;
          attachments?: Json;
          created_by?: string | null;
        };
        Update: {
          topic_id?: string;
          title?: string;
          slug?: string;
          summary?: string;
          content_md?: string;
          estimated_minutes?: number;
          xp_reward?: number;
          order_index?: number;
          is_published?: boolean;
          is_key_lesson?: boolean;
          attachments?: Json;
        };
        Relationships: [
          {
            foreignKeyName: 'lessons_topic_id_fkey';
            columns: ['topic_id'];
            isOneToOne: false;
            referencedRelation: 'topics';
            referencedColumns: ['id'];
          },
        ];
      };
      lesson_progress: {
        Row: {
          id: string;
          user_id: string;
          lesson_id: string;
          status: Database['public']['Enums']['progress_status'];
          check_score: number | null;
          study_seconds: number;
          completed_at: string | null;
          last_viewed_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      lesson_notes: {
        Row: {
          id: string;
          user_id: string;
          lesson_id: string;
          content: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          user_id: string;
          lesson_id: string;
          content?: string;
          updated_at?: string;
        };
        Update: {
          content?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
      questions: {
        Row: {
          id: string;
          topic_id: string;
          lesson_id: string | null;
          question_type: Database['public']['Enums']['question_type'];
          cognitive_level: Database['public']['Enums']['cognitive_level'];
          track: Database['public']['Enums']['topic_track'];
          content_md: string;
          options: Json;
          is_lesson_check: boolean;
          is_published: boolean;
          is_archived: boolean;
          created_by: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          topic_id: string;
          lesson_id?: string | null;
          question_type: Database['public']['Enums']['question_type'];
          cognitive_level: Database['public']['Enums']['cognitive_level'];
          track?: Database['public']['Enums']['topic_track'];
          content_md: string;
          options: Json;
          is_lesson_check?: boolean;
          is_published?: boolean;
          is_archived?: boolean;
          created_by?: string | null;
        };
        Update: {
          topic_id?: string;
          lesson_id?: string | null;
          question_type?: Database['public']['Enums']['question_type'];
          cognitive_level?: Database['public']['Enums']['cognitive_level'];
          track?: Database['public']['Enums']['topic_track'];
          content_md?: string;
          options?: Json;
          is_lesson_check?: boolean;
          is_published?: boolean;
          is_archived?: boolean;
        };
        Relationships: [];
      };
      question_keys: {
        Row: {
          question_id: string;
          correct_answer: Json;
          explanation_md: string;
          updated_at: string;
        };
        Insert: {
          question_id: string;
          correct_answer: Json;
          explanation_md?: string;
        };
        Update: {
          correct_answer?: Json;
          explanation_md?: string;
        };
        Relationships: [];
      };
      practice_attempts: {
        Row: {
          id: string;
          user_id: string;
          question_id: string;
          topic_id: string;
          selected_answer: Json;
          is_correct: boolean;
          score_ratio: number;
          xp_earned: number;
          time_spent_sec: number;
          created_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      exams: {
        Row: {
          id: string;
          title: string;
          slug: string;
          description: string;
          exam_type: Database['public']['Enums']['exam_type'];
          exam_year: number | null;
          source: string;
          duration_minutes: number;
          total_score: number;
          is_published: boolean;
          is_archived: boolean;
          created_by: string | null;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          title: string;
          slug: string;
          description?: string;
          exam_type: Database['public']['Enums']['exam_type'];
          exam_year?: number | null;
          source?: string;
          duration_minutes?: number;
          total_score?: number;
          is_published?: boolean;
          is_archived?: boolean;
          created_by?: string | null;
        };
        Update: {
          title?: string;
          slug?: string;
          description?: string;
          exam_type?: Database['public']['Enums']['exam_type'];
          exam_year?: number | null;
          source?: string;
          duration_minutes?: number;
          total_score?: number;
          is_published?: boolean;
          is_archived?: boolean;
        };
        Relationships: [];
      };
      exam_questions: {
        Row: {
          id: string;
          exam_id: string;
          question_id: string;
          section: Database['public']['Enums']['exam_section'];
          order_index: number;
          points: number;
        };
        Insert: {
          id?: string;
          exam_id: string;
          question_id: string;
          section: Database['public']['Enums']['exam_section'];
          order_index: number;
          points: number;
        };
        Update: {
          section?: Database['public']['Enums']['exam_section'];
          order_index?: number;
          points?: number;
        };
        Relationships: [];
      };
      exam_attempts: {
        Row: {
          id: string;
          exam_id: string;
          user_id: string;
          attempt_number: number;
          chosen_track: Database['public']['Enums']['study_track'];
          status: Database['public']['Enums']['attempt_status'];
          started_at: string;
          submitted_at: string | null;
          time_spent_sec: number;
          score: number | null;
          correct_count: number;
          xp_earned: number;
        };
        Insert: never;
        Update: never;
        Relationships: [
          {
            foreignKeyName: 'exam_attempts_exam_id_fkey';
            columns: ['exam_id'];
            isOneToOne: false;
            referencedRelation: 'exams';
            referencedColumns: ['id'];
          },
        ];
      };
      exam_attempt_answers: {
        Row: {
          id: string;
          attempt_id: string;
          question_id: string;
          selected_answer: Json | null;
          is_correct: boolean | null;
          score_awarded: number;
          updated_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      xp_logs: {
        Row: {
          id: string;
          user_id: string;
          source_type: Database['public']['Enums']['xp_source'];
          source_id: string | null;
          amount: number;
          created_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      daily_mission_templates: {
        Row: {
          id: string;
          code: string;
          title: string;
          description: string;
          action_type: Database['public']['Enums']['mission_action'];
          target_count: number;
          xp_reward: number;
          is_active: boolean;
        };
        Insert: {
          id?: string;
          code: string;
          title: string;
          description?: string;
          action_type: Database['public']['Enums']['mission_action'];
          target_count: number;
          xp_reward: number;
          is_active?: boolean;
        };
        Update: {
          title?: string;
          description?: string;
          target_count?: number;
          xp_reward?: number;
          is_active?: boolean;
        };
        Relationships: [];
      };
      user_daily_missions: {
        Row: {
          id: string;
          user_id: string;
          template_id: string;
          mission_date: string;
          current_count: number;
          target_count: number;
          is_completed: boolean;
          is_claimed: boolean;
          completed_at: string | null;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      badges: {
        Row: {
          id: string;
          code: string;
          name: string;
          description: string;
          icon: string;
          rule_type: string;
          rule_threshold: number;
          xp_bonus: number;
          rule_params: Json;
        };
        Insert: {
          id?: string;
          code: string;
          name: string;
          description: string;
          icon: string;
          rule_type: string;
          rule_threshold: number;
          xp_bonus?: number;
        };
        Update: {
          name?: string;
          description?: string;
          icon?: string;
          xp_bonus?: number;
        };
        Relationships: [];
      };
      user_badges: {
        Row: {
          id: string;
          user_id: string;
          badge_id: string;
          earned_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [
          {
            foreignKeyName: 'user_badges_badge_id_fkey';
            columns: ['badge_id'];
            isOneToOne: false;
            referencedRelation: 'badges';
            referencedColumns: ['id'];
          },
        ];
      };
      companion_items: {
        Row: {
          id: string;
          slot: 'hat' | 'glasses' | 'neck' | 'color' | 'bg';
          name: string;
          unlock_level: number;
          created_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      practice_group_completions: {
        Row: {
          id: string;
          user_id: string;
          topic_id: string;
          group_no: number;
          question_count: number;
          correct_count: number;
          stars: number;
          best_stars: number;
          xp_awarded: number;
          first_completed_at: string;
          updated_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
      assignments: {
        Row: {
          id: string;
          target_class_name: string | null;
          teacher_id: string;
          title: string;
          description: string;
          assignment_type: Database['public']['Enums']['assignment_type'];
          target_id: string;
          target_count: number;
          due_at: string | null;
          is_published: boolean;
          created_at: string;
          updated_at: string;
        };
        Insert: {
          id?: string;
          target_class_name?: string | null;
          teacher_id: string;
          title: string;
          description?: string;
          assignment_type: Database['public']['Enums']['assignment_type'];
          target_id: string;
          target_count?: number;
          due_at?: string | null;
          is_published?: boolean;
        };
        Update: {
          target_class_name?: string | null;
          title?: string;
          description?: string;
          target_count?: number;
          due_at?: string | null;
          is_published?: boolean;
        };
        Relationships: [];
      };
      assignment_submissions: {
        Row: {
          id: string;
          assignment_id: string;
          student_id: string;
          status: Database['public']['Enums']['submission_status'];
          score: number | null;
          completed_at: string | null;
          updated_at: string;
        };
        Insert: {
          id?: string;
          assignment_id: string;
          student_id: string;
          status?: Database['public']['Enums']['submission_status'];
          score?: number | null;
          completed_at?: string | null;
        };
        Update: {
          status?: Database['public']['Enums']['submission_status'];
          score?: number | null;
          completed_at?: string | null;
        };
        Relationships: [];
      };
      audit_logs: {
        Row: {
          id: string;
          actor_id: string | null;
          action: string;
          entity_type: string;
          entity_id: string | null;
          metadata: Json;
          created_at: string;
        };
        Insert: never;
        Update: never;
        Relationships: [];
      };
    };
    Views: Record<string, never>;
    Functions: {
      ensure_daily_missions: {
        Args: Record<PropertyKey, never>;
        Returns: {
          id: string;
          template_id: string;
          code: string;
          title: string;
          description: string;
          action_type: Database['public']['Enums']['mission_action'];
          current_count: number;
          target_count: number;
          xp_reward: number;
          is_completed: boolean;
          is_claimed: boolean;
          mission_date: string;
        }[];
      };
      claim_daily_mission: {
        Args: { p_user_mission_id: string };
        Returns: Json;
      };
      get_student_home: {
        Args: Record<PropertyKey, never>;
        Returns: Json;
      };
      get_leaderboard_v2: {
        Args: { p_period?: string; p_scope?: string; p_limit?: number };
        Returns: Json;
      };
      set_my_companion: {
        Args: { p_companion: string };
        Returns: string;
      };
      set_my_companion_outfit: {
        Args: { p_outfit: Json };
        Returns: Json;
      };
      mark_lesson_viewed: {
        Args: { p_lesson_id: string };
        Returns: undefined;
      };
      record_lesson_study_time: {
        Args: { p_lesson_id: string; p_delta_seconds: number };
        Returns: number;
      };
      complete_lesson: {
        Args: { p_lesson_id: string };
        Returns: Json;
      };
      get_practice_questions: {
        Args: {
          p_topic_id?: string | null;
          p_track?: Database['public']['Enums']['topic_track'] | null;
          p_cognitive_level?: Database['public']['Enums']['cognitive_level'] | null;
          p_question_type?: Database['public']['Enums']['question_type'] | null;
          p_mode?: string;
          p_limit?: number;
          p_code_language?: string | null;
        };
        Returns: {
          id: string;
          topic_id: string;
          lesson_id: string | null;
          question_type: Database['public']['Enums']['question_type'];
          cognitive_level: Database['public']['Enums']['cognitive_level'];
          track: Database['public']['Enums']['topic_track'];
          content_md: string;
          options: Json;
        }[];
      };
      get_practice_groups: {
        Args: { p_topic_id: string };
        Returns: {
          group_no: number;
          question_count: number;
          biet_count: number;
          hieu_count: number;
          van_dung_count: number;
          answered_count: number;
          correct_count: number;
          stars: number | null;
          best_stars: number | null;
          completed_at: string | null;
        }[];
      };
      get_students_practice_group_progress: {
        Args: { p_class_name?: string | null };
        Returns: Json;
      };
      get_practice_group_questions: {
        Args: { p_topic_id: string; p_group_no: number };
        Returns: {
          id: string;
          topic_id: string;
          lesson_id: string | null;
          question_type: Database['public']['Enums']['question_type'];
          cognitive_level: Database['public']['Enums']['cognitive_level'];
          track: Database['public']['Enums']['topic_track'];
          content_md: string;
          options: Json;
        }[];
      };
      submit_practice_answer: {
        Args: {
          p_question_id: string;
          p_selected_answer: Json;
          p_time_spent_sec?: number;
        };
        Returns: Json;
      };
      teacher_upsert_question: {
        Args: {
          p_id: string | null;
          p_topic_id: string;
          p_lesson_id: string | null;
          p_question_type: Database['public']['Enums']['question_type'];
          p_cognitive_level: Database['public']['Enums']['cognitive_level'];
          p_content_md: string;
          p_options: Json;
          p_correct_answer: Json;
          p_explanation_md: string;
          p_is_published?: boolean;
        };
        Returns: string;
      };
      teacher_import_questions: {
        Args: { p_rows: Json };
        Returns: Json;
      };
      start_exam_attempt: {
        Args: {
          p_exam_id: string;
          p_chosen_track: Database['public']['Enums']['study_track'];
        };
        Returns: string;
      };
      get_exam_attempt_questions: {
        Args: { p_attempt_id: string };
        Returns: Json;
      };
      save_exam_answer: {
        Args: { p_attempt_id: string; p_question_id: string; p_selected_answer: Json | null };
        Returns: Json;
      };
      submit_exam_attempt: {
        Args: { p_attempt_id: string };
        Returns: Json;
      };
      get_exam_attempt_review: {
        Args: { p_attempt_id: string };
        Returns: Json;
      };
      publish_exam: {
        Args: { p_exam_id: string };
        Returns: Json;
      };
      get_exam_catalog: {
        Args: Record<PropertyKey, never>;
        Returns: Json;
      };
      get_my_exam_history: {
        Args: { p_limit?: number };
        Returns: Json;
      };
      teacher_import_exam_questions: {
        Args: { p_exam_id: string; p_rows: Json };
        Returns: Json;
      };
      teacher_assign_exam: {
        Args: {
          p_exam_id: string;
          p_title: string;
          p_description?: string;
          p_due_at?: string | null;
          p_class_name?: string | null;
          p_student_ids?: string[] | null;
        };
        Returns: string;
      };
      get_exam_student_results: {
        Args: { p_exam_id: string; p_class_name?: string | null };
        Returns: Json;
      };
      get_my_topic_mastery: {
        Args: Record<PropertyKey, never>;
        Returns: {
          topic_id: string;
          code: string;
          title: string;
          track: Database['public']['Enums']['topic_track'];
          lessons_completed: number;
          lessons_total: number;
          practice_accuracy_biet: number | null;
          practice_accuracy_hieu: number | null;
          practice_accuracy_van_dung: number | null;
          mastery: number | null;
        }[];
      };
      get_leaderboard: {
        Args: {
          p_scope?: string;
          p_period?: string;
          p_class_name?: string | null;
          p_limit?: number;
        };
        Returns: {
          rank: number;
          display_name: string;
          avatar_url: string | null;
          class_name: string | null;
          level: number;
          xp: number;
          period_xp: number;
          is_current_user: boolean;
        }[];
      };
      get_students_overview: {
        Args: { p_class_name?: string | null };
        Returns: Json;
      };
      get_students_progress: {
        Args: { p_class_name?: string | null; p_for_export?: boolean };
        Returns: {
          student_id: string;
          username: string;
          full_name: string;
          display_name: string;
          class_name: string | null;
          track: Database['public']['Enums']['study_track'];
          xp: number;
          level: number;
          streak_days: number;
          last_active_date: string | null;
          must_change_password: boolean;
          is_active: boolean;
          lessons_completed: number;
          practice_answered: number;
          practice_accuracy: number | null;
          exams_submitted: number;
          avg_exam_score: number | null;
          assignments_total: number;
          assignments_completed: number;
          assignments_overdue: number;
          needs_attention: boolean;
          attention_reasons: string[];
        }[];
      };
      get_students_topic_stats: {
        Args: { p_class_name?: string | null };
        Returns: {
          topic_id: string;
          code: string;
          title: string;
          track: Database['public']['Enums']['topic_track'];
          lesson_completion_rate: number | null;
          practice_attempts: number;
          practice_accuracy: number | null;
          exam_answers: number;
          exam_accuracy: number | null;
        }[];
      };
      get_students_exam_stats: {
        Args: { p_exam_id?: string | null; p_class_name?: string | null };
        Returns: Json;
      };
      get_teacher_analytics: {
        Args: { p_class_name?: string | null };
        Returns: Json;
      };
      get_student_detail_report: {
        Args: { p_student_id: string };
        Returns: Json;
      };
      teacher_create_assignment: {
        Args: {
          p_assignment_type: Database['public']['Enums']['assignment_type'];
          p_target_id: string;
          p_title: string;
          p_description?: string;
          p_target_count?: number;
          p_due_at?: string | null;
          p_class_name?: string | null;
          p_student_ids?: string[] | null;
        };
        Returns: string;
      };
      get_teacher_assignments: {
        Args: { p_class_name?: string | null };
        Returns: Json;
      };
      teacher_get_assignment_detail: {
        Args: { p_assignment_id: string };
        Returns: Json;
      };
      admin_search_users: {
        Args: {
          p_query?: string | null;
          p_role?: Database['public']['Enums']['user_role'] | null;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: {
          id: string;
          username: string;
          full_name: string;
          display_name: string;
          class_name: string | null;
          role: Database['public']['Enums']['user_role'];
          track: Database['public']['Enums']['study_track'];
          is_active: boolean;
          must_change_password: boolean;
          created_at: string;
          last_sign_in_at: string | null;
          total_count: number;
        }[];
      };
      admin_set_user_role: {
        Args: {
          p_target_user_id: string;
          p_new_role: Database['public']['Enums']['user_role'];
        };
        Returns: Json;
      };
    };
    Enums: {
      user_role: 'student' | 'teacher' | 'admin';
      study_track: 'cs' | 'ict';
      topic_track: 'common' | 'cs' | 'ict';
      progress_status: 'not_started' | 'in_progress' | 'completed';
      question_type: 'mcq' | 'true_false_group';
      cognitive_level: 'biet' | 'hieu' | 'van_dung';
      exam_type: 'official' | 'sample' | 'mock' | 'topic_test';
      exam_section: 'part1_mcq' | 'part2_common' | 'part2_cs' | 'part2_ict';
      attempt_status: 'in_progress' | 'submitted' | 'expired';
      xp_source: 'lesson' | 'practice' | 'exam' | 'mission' | 'streak' | 'badge' | 'progress' | 'assignment' | 'practice_group';
      mission_action:
        | 'complete_lesson'
        | 'answer_practice_correct'
        | 'submit_exam'
        | 'earn_xp'
        | 'answer_practice'
        | 'review_wrong'
        | 'complete_practice_set'
        | 'complete_practice_group';
      /** profiles.companion là text có CHECK (không phải ENUM trong CSDL) */
      companion_kind:
        | 'bit'
        | 'byte'
        | 'pixel'
        | 'code'
        | 'panda'
        | 'capy'
        | 'duck'
        | 'bunny'
        | 'unicorn'
        | 'axolotl'
        | 'fox'
        | 'penguin';
      assignment_type: 'lesson' | 'practice_topic' | 'exam';
      submission_status: 'pending' | 'in_progress' | 'completed' | 'late';
    };
    CompositeTypes: Record<string, never>;
  };
};
