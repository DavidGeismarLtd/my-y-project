module Seed
  module ThreeSixtyLearning
    class CreateProductsService < ::Seed::CreateProductsService
      def learning_item_seed
        [
          path,
          program,
          group
        ]
      end

      def group
        @group ||= account.three_sixty_learning_groups.first
      end

      def program
        @program ||= account.three_sixty_learning_programs.first
      end

      def path
        @path ||= account.three_sixty_learning_paths.first
      end
    end
  end
end
