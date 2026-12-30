require 'open3'

module Md2key
  class Highlight
    DEFAULT_EXTENSION = "txt"
    # `highlight -S` also accepts a path to a syntax definition, which is an executable Lua script.
    # Reject "." and "/" so that an untrusted markdown can only specify a language name.
    EXTENSION_PATTERN = /\A[A-Za-z0-9_+#][A-Za-z0-9_+#-]*\z/

    class << self
      def pbcopy_highlighted_code(code)
        ensure_highlight_availability

        extension = code.extension.to_s
        extension = DEFAULT_EXTENSION unless extension.match?(EXTENSION_PATTERN)

        # Avoid using a shell because `extension` comes from markdown. `chdir` is for preventing
        # `highlight` from falling back to ./langDefs/*.lang in the current directory.
        highlight = %W[highlight -O rtf -K 28 -s rdark -k Monaco -S #{extension} -u utf-8]
        Open3.pipeline_w([*highlight, chdir: '/'], ['pbcopy']) do |stdin, _|
          stdin.write(code.source)
        end
      end

      private

      def ensure_highlight_availability
        return if system('which -s highlight')

        abort "`highlight` is not available. Try `brew install highlight`."
      end
    end
  end
end
