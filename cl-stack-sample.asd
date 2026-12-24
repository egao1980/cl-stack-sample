;;;; A sample Common Lisp project on cl-stack: a small library, its Rove
;;;; tests, and an AI agent that uses the library as a tool. Dependencies come
;;;; from OCI through cl-repo (`cl-repo sync`, `cl-repo test`).

(defsystem "cl-stack-sample"
  :version "0.1.0"
  :description "Durations like \"1h30m\": parse, format, add — with conditions and restarts"
  :author "Nikolai Matiushev"
  :license "MIT"
  :pathname "src"
  :serial t
  :components ((:file "package")
               (:file "conditions")
               (:file "duration"))
  :in-order-to ((test-op (test-op "cl-stack-sample/tests"))))

(defsystem "cl-stack-sample/tests"
  :depends-on ("cl-stack-sample" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "duration-test"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))

(defsystem "cl-stack-sample/agent"
  :version "0.2.0"
  :description "An ai-agent-protocol agent with the duration library as its tool"
  :depends-on ("cl-stack-sample"
               (:version "ai-agent-protocol" "0.16.0")
               (:version "llm-protocol" "0.7.1")
               (:version "llm-protocol-anthropic" "0.5.0")
               (:version "llm-protocol-openai" "0.8.0")
               "json-protocol" "json-backend-jzon"
               "event-protocol" "event-backend-libuv"
               "http-backend-async"
               ;; Content-Encoding backends: the async client advertises zstd,
               ;; brotli and snappy and warns when one is not loaded.
               "http-encoding-zstd" "http-encoding-brotli" "http-encoding-snappy")
  :pathname "agent"
  :serial t
  :components ((:file "agent"))
  :in-order-to ((test-op (test-op "cl-stack-sample/agent-tests"))))

(defsystem "cl-stack-sample/agent-tests"
  :depends-on ("cl-stack-sample/agent" (:version "rove" "0.15.1") (:version "rove-fixtures" "0.1.2"))
  :pathname "tests"
  :serial t
  :components ((:file "agent-test"))
  :perform (test-op (o c)
             (unless (symbol-call :rove :run c)
               (error "tests failed for ~A" (component-name c)))))

(defsystem "cl-stack-sample/vllm"
  :version "0.1.0"
  :description "In-process vllm.cpp provider (\"vllm-cpp:<gguf>\") for the duration agent"
  :depends-on ("cl-stack-sample/agent"
               (:version "llm-backend-vllm-cpp" "0.3.2")
               (:version "vllm-cpp" "0.2.2"))
  :pathname "vllm"
  :components ((:file "vllm")))
