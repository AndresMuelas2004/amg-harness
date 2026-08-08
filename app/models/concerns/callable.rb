module Callable
  # `Model::Operation.call(args) { ... }` == `new(args).call { ... }`. The block is
  # forwarded to the instance `call`, not the constructor, so streaming operations
  # (LLM::Turn) can yield to their caller.
  def call(*args, **kwargs, &block)
    new(*args, **kwargs).call(&block)
  end
end
